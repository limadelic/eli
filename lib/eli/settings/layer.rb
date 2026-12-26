require 'yaml'
require_relative 'patterns'
require_relative 'pattern_entry'

module Eli
  module Settings
    class Layer
      attr_reader :map, :note

      def initialize(path, cwd)
        @path = path
        @cwd = cwd
        @map = {}
        @note = path.readable? ? read : "#{rel} cannot be read"
      end

      def ok?
        note.nil?
      end

      def rel
        @path.relative_path_from(@cwd).to_s
      end

      def patterns
        value = map['patterns']
        value.is_a?(Hash) ? value.select { |_, entry| entry.is_a?(Hash) } : {}
      end

      def pattern_faults
        Patterns.faults(map['patterns'])
      end

      private

      def read
        data = Yaml.load(Utf8.read(@path), aliases: true)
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
