module Eli
  module Fork
    class Index
      ROW = /\A- ([^:\s]+): (.+)\z/
      LOCALS = Local::Checks::Check::LOCALS

      def initialize(file)
        @file = file
      end

      def pairs
        rows.uniq(&:first)
      end

      def names
        pairs.map(&:first)
      end

      private

      def rows
        Local::Rows.new(text).to_a.select { |row| row.owner == LOCALS }
          .filter_map { |row| ROW.match(row.text)&.captures }
      end

      def text
        File.file?(@file) ? Utf8.read(@file) : ''
      end
    end
  end
end
