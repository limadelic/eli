require_relative '../../../output/finding'

module Eli
  module Kinds
    module Claude
      module Agent
        class Steps
          Finding = Output::Finding

          def initialize(body, max)
            @body = body
            @max = max
          end

          def findings
            @body.groups.select { |steps| steps.size > @max }
              .map { |steps| finding(steps) }
          end

          private

          def finding(steps)
            Finding.new(steps[@max].line, nil, advice(steps.size))
          end

          def advice(count)
            "steps #{count} > #{@max}, cut #{count - @max} or split the section"
          end
        end
      end
    end
  end
end
