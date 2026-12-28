require_relative '../disk'

module Eli
  module Fork
    class Index
      FILE = 'CLAUDE.local.md'.freeze
      ROW = /\A- ([^:\s]+): (.+)\z/
      LOCALS = '## Locals'.freeze
      attr_reader :file

      def self.file_in(folder) = File.join(folder, FILE)

      def self.index?(name) = name == FILE

      def initialize(file)
        @file = file
      end

      def pairs
        rows.uniq(&:first)
      end

      def path(name)
        pairs.to_h[name]
      end

      def names
        pairs.map(&:first)
      end

      def unread?
        Disk.file?(@file) && !Disk.readable?(@file)
      end

      private

      def rows
        Local.rows(text).to_a.select { |row| row.owner == LOCALS }
          .filter_map { |row| ROW.match(row.text)&.captures }
      end

      def text
        Disk.file?(@file) && Disk.readable?(@file) ? Utf8.read(@file) : ''
      end
    end
  end
end
