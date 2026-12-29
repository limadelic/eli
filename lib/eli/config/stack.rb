require 'pathname'
require_relative 'disk'
require_relative '../output/terminal'
require_relative '../output/error'
require_relative 'layer'
require_relative 'keys'

module Eli
  module Config
    class Stack
      include Output
      FILE = '.eli.yml'

      def initialize(cwd, home)
        @cwd = Pathname.new(cwd).expand_path
        @home = Pathname.new(home)
        @layers = sources(@home).map { |path| Layer.new(path, @cwd, @home) }
      end

      def notes
        broken + invalid + unknown + faulty
      end

      def check
        raise Error, notes.join("\n") if halted?

        notes.each { |note| Terminal.warn(note) }
        unknown? ? 2 : 0
      end

      def merged
        ok.reverse.reduce({}) { |map, layer| map.merge(layer.map) }
      end

      def patterns
        ok.reverse.reduce({}) { |map, layer| map.merge(layer.patterns) }
      end

      def halted?
        broken.any? || invalid.any? || faulty.any?
      end

      def unknown?
        unknown.any?
      end

      private

      def sources(home)
        up = @cwd.ascend.map { |dir| dir + FILE }
        (up + [home + '.claude' + 'skills' + FILE])
          .select { |path| Layer.present?(path) }
          .uniq { |path| Disk.real(path) }
      end

      def ok
        @layers.select(&:ok?)
      end

      def broken
        @layers.reject(&:ok?).flat_map(&:notes)
      end

      def invalid
        ok.flat_map do |layer|
          Keys.invalid(layer.map).map do |key, value|
            "#{layer.rel} #{key}: invalid value #{Keys.json(value)}"
          end
        end
      end

      def faulty
        ok.flat_map do |layer|
          layer.bad_patterns.map { |why| "#{layer.rel} #{why}" }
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
