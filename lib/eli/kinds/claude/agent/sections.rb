require_relative '../../../output/finding'

module Eli
  module Kinds
    module Claude
      module Agent
        class Sections
          Finding = Output::Finding

          def initialize(body, max)
            @body = body
            @max = max
          end

          def findings
            heads = @body.headings
            return [] unless heads.size > @max

            text = "sections #{heads.size} > #{@max}"
            [Finding.new(heads[@max].line, nil, text)]
          end
        end
      end
    end
  end
end
