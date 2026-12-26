module Eli
  module Agent
    class Steps
      def initialize(body, max)
        @body = body
        @max = max
      end

      def faults
        @body.groups.select { |steps| steps.size > @max }
          .map { |steps| fault(steps) }
      end

      private

      def fault(steps)
        Fault.new(steps[@max].line, nil, "steps #{steps.size} > #{@max}")
      end
    end
  end
end
