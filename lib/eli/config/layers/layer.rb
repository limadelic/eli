require 'pathname'
require 'yaml'
require_relative '../words'
require_relative '../word'
require_relative '../disk'
require_relative '../yaml'
require_relative '../broken'
require_relative '../keys'

module Eli
  module Config
    module Layers
      class Layer
        attr_reader :map, :notes

        def self.label(path, cwd, home)
          file = place(path)
          return file.basename.to_s if file.dirname == Disk.real(cwd)

          top = Disk.real(home)
          return full(path) unless file.ascend.include?(top)

          "~/#{file.relative_path_from(top)}"
        end

        def self.place(path)
          path = Pathname.new(full(path))
          Disk.real(path.dirname) + path.basename
        end

        def self.full(path)
          Disk.expand(path.to_s)
        end

        def self.present?(path)
          Disk.present?(path.to_s)
        end

        def initialize(path, cwd, home)
          @path = path
          @cwd = cwd
          @home = home
          @map = {}
          @notes = readable? ? read : [Disk.unread(rel, @path.to_s)]
        end

        def note
          notes.first
        end

        def ok?
          notes.empty?
        end

        def folder?
          Disk.directory?(@path.to_s)
        end

        def rel
          self.class.label(@path, @cwd, @home)
        end

        def patterns
          value = map['patterns']
          value.is_a?(Hash) ? value.select { |_, entry| entry.is_a?(Hash) } : {}
        end

        def bad_patterns
          Words.faults(map['patterns'])
        end

        private

        def readable?
          Disk.file?(@path.to_s) && Disk.readable?(@path.to_s)
        end

        def read
          body
        rescue Broken => error
          ["#{rel}#{at(error)} does not parse, repair the yaml"]
        rescue Utf16
          ["#{rel} #{Disk.wide}"]
        end

        def body
          text = Disk.read(@path)
          tags = Yaml.tags(text)
          tags.any? ? tags.map { |tag| tagged(tag) } : settings(text)
        end

        def settings(text)
          data = Yaml.settings(text)
          return ["#{rel} is not a map"] unless map?(data)

          @map = Keys.plain(data.to_h)
          []
        end

        def at(error)
          error.line ? ":#{error.line}" : ''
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
end
