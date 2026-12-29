require_relative '../../../schema/fault'

module Eli
  module Kinds
    module Claude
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

            text = "sections #{heads.size} > #{@max}"
            [Fault.new(heads[@max].line, nil, text)]
          end
        end
      end
    end
  end
end
