module Eli
  class Pr
    class Diff
      def initialize(text)
        @rows = text.split("\n").reject(&:empty?).map { |row| row.split("\t") }
      end

      def files
        @rows.size
      end

      def added
        @rows.sum { |row| row[0].to_i }
      end
    end
  end
end
