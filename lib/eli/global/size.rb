module Eli
  class Global
    class Size
      def initialize(text, label)
        @rows = text.gsub("\r\n", "\n").tr("\r", "\n").lines
        @label = label
      end

      def lines
        return [] if @rows.size <= max

        ["#{@label}:#{max + 1} size #{@rows.size} > #{max}"]
      end

      private

      def max
        Limits::GLOBAL_MAX_LINES
      end
    end
  end
end
