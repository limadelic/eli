require_relative '../schema/fault'

module Eli
  module Agent
    class Sections
      Fault = Schema::Fault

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
