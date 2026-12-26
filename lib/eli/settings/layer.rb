require 'pathname'
require 'yaml'
require_relative 'patterns'
require_relative 'pattern_entry'

module Eli
  module Settings
    class Layer
      attr_reader :map, :notes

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

      def self.present?(path)
        path.file? || (path.symlink? && !path.exist?)
      end

      def initialize(path, cwd, home = Dir.home)
        @path = path
        @cwd = cwd
        @home = home
        @map = {}
        @notes = path.readable? ? read : ["#{rel} cannot be read"]
      end

      def note
        notes.first
      end

      def ok?
        notes.empty?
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
        body
      rescue Psych::Exception
        ["#{rel} does not parse"]
      rescue Wide
        ["#{rel} is not UTF-8"]
      end

      def body
        text = Utf8.read(@path)
        tags = Yaml.tags(text)
        tags.any? ? tags.map { |tag| tagged(tag) } : settings(text)
      end

      def settings(text)
        data = Yaml.settings(text)
        return ["#{rel} is not a map"] unless map?(data)

        @map = Keys.plain(data.to_h)
        []
      end

      def tagged(tag)
        "#{rel} has a tag #{tag}, eli takes no tags"
      end

      def map?(data)
        data.nil? || data.is_a?(Hash)
      end
    end
  end
end
