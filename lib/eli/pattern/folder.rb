require 'pathname'
require_relative 'template'

module Eli
  module Pattern
    class Folder
      def initialize(word, folder, rows, home = Dir.home)
        @word = word
        @folder = folder
        @rows = rows
        @home = home
      end

      def names
        [File.basename(File.expand_path(@folder))]
      end

      def lines
        names.flat_map { |name| name_lines(name) }
      end

      def files
        names.flat_map { |name| name_files(name) }
      end

      def locked
        stuck_dirs + unreadable
      end

      private

      def name_lines(name)
        reachable(name).reject { |_, rel| exist?(rel) }.map do |kind, rel|
          "#{@folder} #{@word}/#{kind} has no file #{rel}"
        end
      end

      def name_files(name)
        reachable(name).select { |_, rel| exist?(rel) }.map do |kind, rel|
          [kind, disk(rel), shown(rel)]
        end
      end

      def stuck_dirs
        all_paths.flat_map { |_, rel| stuck(disk(rel)) }.uniq
      end

      def unreadable
        names.flat_map { |name| reachable(name) }
          .select { |_, rel| exist?(rel) && !readable?(rel) }
          .map { |_, rel| shown(rel) }
      end

      def all_paths
        names.flat_map { |name| paths(name) }
      end

      def reachable(name)
        paths(name).reject { |_, rel| stuck(disk(rel)).any? }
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

      def paths(name)
        @rows.map { |kind, rel| [kind, rel.gsub('{name}') { name }] }
      end
    end
  end
end
