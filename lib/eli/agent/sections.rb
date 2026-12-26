module Eli
  module Agent
    class Sections
      def initialize(body, max)
        @body = body
        @max = max
      end

      def faults
        heads = @body.headings
        return [] unless heads.size > @max

        [Fault.new(heads[@max].line, nil, "sections #{heads.size} > #{@max}")]
      end
    end
  end
end
