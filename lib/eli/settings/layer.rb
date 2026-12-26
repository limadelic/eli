require 'pathname'
require 'yaml'
require_relative 'patterns'
require_relative 'pattern_entry'

module Eli
  module Settings
    class Layer
      attr_reader :map, :note

      def self.label(path, cwd, home)
        file = place(path)
        return file.basename.to_s if file.dirname == real(cwd)

        top = real(home)
        return "~/#{file.relative_path_from(top)}" if file.ascend.include?(top)

        Pathname.new(path).expand_path.to_s
      end

      def self.place(path)
        path = Pathname.new(path).expand_path
        real(path.dirname) + path.basename
      end

      def self.real(path)
        path = Pathname.new(path).expand_path
        path.exist? ? path.realpath : path
      end

      def initialize(path, cwd, home = Dir.home)
        @path = path
        @cwd = cwd
        @home = home
        @map = {}
        @note = path.readable? ? read : "#{rel} cannot be read"
      end

      def ok?
        note.nil?
      end

      def rel
        self.class.label(@path, @cwd, @home)
      end

      def patterns
        value = map['patterns']
        value.is_a?(Hash) ? value.select { |_, entry| entry.is_a?(Hash) } : {}
      end

      def bad_patterns
        Patterns.faults(map['patterns'])
      end

      private

      def read
        data = Yaml.settings(Utf8.read(@path))
        @map = Keys.plain(data.to_h) if map?(data)
        map?(data) ? nil : "#{rel} is not a map"
      rescue Psych::Exception
        "#{rel} does not parse"
      end

      def map?(data)
        data.nil? || data.is_a?(Hash)
      end
    end
  end
end
