require 'pathname'

module Eli
  module Pattern
    class Folder
      def initialize(word, folder, rows)
        @word = word
        @folder = folder
        @name = name_of(folder)
        @rows = rows
      end

      def lines
        reachable.reject { |_, rel| exist?(rel) }.map do |kind, rel|
          "#{@folder} #{@word}/#{kind} has no file #{rel}"
        end
      end

      def files
        reachable.select { |_, rel| exist?(rel) }.map do |kind, rel|
          [kind, full(rel)]
        end
      end

      def locked
        stuck_dirs + unreadable
      end

      private

      def name_of(folder)
        path = File.expand_path(folder)
        path == '/' ? '' : File.basename(path)
      end

      def reachable
        paths.reject { |_, rel| stuck(full(rel)).any? }
      end

      def stuck_dirs
        paths.flat_map { |_, rel| stuck(full(rel)) }.uniq
      end

      def unreadable
        reachable.select { |_, rel| exist?(rel) && !readable?(rel) }
          .map { |_, rel| full(rel) }
      end

      def stuck(path)
        Pathname.new(path).ascend.map(&:to_s).select do |dir|
          File.directory?(dir) && !File.executable?(dir)
        end
      end

      def readable?(rel)
        File.readable?(full(rel))
      end

      def exist?(rel)
        File.exist?(full(rel))
      end

      def full(rel)
        File.join(@folder, rel)
      end

      def paths
        @rows.map { |kind, rel| [kind, rel.gsub('{name}') { @name }] }
      end
    end
  end
end
