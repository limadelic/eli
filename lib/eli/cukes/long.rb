require_relative '../output/finding'

module Eli
  module Cukes
    class Long
      Finding = Output::Finding

      def initialize(rows, max)
        @rows = rows
        @max = max
      end

      def findings
        @rows.filter_map do |row|
          count = row.text.size
          Finding.new(row.line, nil, advice(count)) if count > @max
        end
      end

      private

      def advice(count)
        "line #{count} > #{@max}, write a shorter one"
      end
    end
  end
end
