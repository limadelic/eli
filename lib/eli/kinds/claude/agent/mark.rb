require_relative '../../../schema/fault'

module Eli
  module Kinds
    module Claude
      module Agent
        class Mark
          Fault = Schema::Fault

          def initialize(body, want)
            @body = body
            @want = want
          end

          def faults
            @body.steps
              .select { |step| step.kind == :item && step.mark != @want }
              .map { |item| fault(item) }
          end

          private

          def fault(item)
            Fault.new(item.line, nil, "bullet #{item.mark} must be #{@want}")
          end
        end
      end
    end
  end
end
