module Eli
  module Agent
    class Chars
      def initialize(body, max)
        @body = body
        @max = max
      end

      def faults
        @body.steps.select { |step| size(step) > @max }
          .map { |step| fault(step) }
      end

      private

      def size(step)
        Local::Reader::Text.squeeze(Table.plain(step)).size
      end

      def fault(step)
        Fault.new(step.line, nil, advice(size(step)))
      end

      def advice(count)
        "step #{count} > #{@max}, cut #{count - @max}"
      end
    end
  end
end
