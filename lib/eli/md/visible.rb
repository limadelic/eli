module Eli
  module Md
    class Visible
      FENCE = /\A\s*(`{3,}|~{3,})/
      CLOSE = /\A\s*(`{3,}|~{3,})\s*\z/
      BARE = /\A[ #]*\z/

      def initialize(rows, front: true)
        @rows = rows
        @front = front ? top : 0
      end

      def rows
        fence = nil
        @rows.each_with_index.map do |row, index|
          before, fence = fence, toggle(fence, row)
          hidden(before, fence, index) || bare(row) ? "\n" : row
        end
      end

      private

      def hidden(before, fence, index)
        before || fence || index < @front
      end

      def bare(row)
        BARE.match?(row.chomp)
      end

      def toggle(fence, row)
        return row[FENCE, 1] if fence.nil?

        closes?(fence, row) ? nil : fence
      end

      def closes?(fence, row)
        mark = row[CLOSE, 1].to_s
        mark[0] == fence[0] && mark.size >= fence.size
      end

      def top
        rest = @rows.drop(1).index { |row| row.chomp == '---' }
        @rows.first&.chomp == '---' && rest ? rest + 2 : 0
      end
    end
  end
end
