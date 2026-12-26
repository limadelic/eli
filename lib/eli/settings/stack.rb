require 'pathname'

module Eli
  module Settings
    class Stack
      FILE = '.eli.yml'

      def initialize(cwd, home = Dir.home)
        @cwd = Pathname.new(cwd).expand_path
        @layers = sources(Pathname.new(home))
          .map { |path| Layer.new(path, @cwd) }
      end

      def notes
        broken + invalid + unknown
      end

      def merged
        ok.reverse.reduce({}) { |map, layer| map.merge(layer.map) }
      end

      def patterns
        ok.reverse.reduce({}) { |map, layer| map.merge(layer.patterns) }
      end

      def halted?
        broken.any? || invalid.any?
      end

      def unknown?
        unknown.any?
      end

      private

      def sources(home)
        up = @cwd.ascend.map { |dir| dir + FILE }
        (up + [home + '.claude' + 'skills' + FILE])
          .select(&:file?).uniq(&:realpath)
      end

      def ok
        @layers.select(&:ok?)
      end

      def broken
        @layers.reject(&:ok?).map(&:note)
      end

      def invalid
        ok.flat_map do |layer|
          Keys.invalid(layer.map).map do |key, value|
            "#{layer.rel} #{key}: invalid value #{Keys.json(value)}"
          end
        end
      end

      def unknown
        ok.flat_map do |layer|
          Keys.unknown(layer.map).map do |key|
            "#{layer.rel} unknown rule #{key}"
          end
        end
      end
    end
  end
end
