require 'pathname'

module Eli
  module Pattern
    class Folder
      def initialize(word, folder, rows, home = Dir.home)
        @word = word
        @folder = folder
        @name = name_of(folder)
        @rows = rows
        @home = home
      end

      def lines
        reachable.reject { |_, rel| exist?(rel) }.map do |kind, rel|
          "#{@folder} #{@word}/#{kind} has no file #{rel}"
        end
      end

      def files
        reachable.select { |_, rel| exist?(rel) }.map do |kind, rel|
          [kind, disk(rel), shown(rel)]
        end
      end

      def locked
        stuck_dirs + unreadable
      end

      private

      def name_of(folder)
        File.basename(File.expand_path(folder))
      end

      def reachable
        paths.reject { |_, rel| stuck(disk(rel)).any? }
      end

      def stuck_dirs
        paths.flat_map { |_, rel| stuck(disk(rel)) }.uniq
      end

      def unreadable
        reachable.select { |_, rel| exist?(rel) && !readable?(rel) }
          .map { |_, rel| shown(rel) }
      end

      def stuck(path)
        Pathname.new(path).ascend.map(&:to_s).select do |dir|
          File.directory?(dir) && !File.executable?(dir)
        end
      end

      def readable?(rel)
        File.readable?(disk(rel))
      end

      def exist?(rel)
        File.exist?(disk(rel))
      end

      def home?(rel)
        rel.start_with?('~/')
      end

      def disk(rel)
        home?(rel) ? File.join(@home, rel.delete_prefix('~/')) : shown(rel)
      end

      def shown(rel)
        home?(rel) ? rel : File.join(@folder, rel)
      end

      def paths
        @rows.map { |kind, rel| [kind, rel.gsub('{name}') { @name }] }
      end
    end
  end
end
