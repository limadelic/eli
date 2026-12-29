require_relative '../../../schema/fault'

module Eli
  module Kinds
    module Claude
      module Agent
        class Steps
          Fault = Schema::Fault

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
            Fault.new(steps[@max].line, nil, advice(steps.size))
          end

          def advice(count)
            "steps #{count} > #{@max}, cut #{count - @max} or split the section"
          end
        end
      end
    end
  end
end
