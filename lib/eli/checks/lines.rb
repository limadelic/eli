module Eli
  module Checks
    class Lines
      def initialize(document, max)
        @document = document
        @max = max
      end

      def faults
        return [] if @document.size <= @max

        ["#{@document.label}:#{@max + 1} lines #{@document.size} > #{@max}"]
      end
    end
  end
end
