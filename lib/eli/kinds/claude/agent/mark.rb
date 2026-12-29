require_relative '../../../output/finding'

module Eli
  module Kinds
    module Claude
      module Agent
        class Mark
          Finding = Output::Finding

          def initialize(body, want)
            @body = body
            @want = want
          end

          def findings
            @body.steps
              .select { |step| step.kind == :item && step.mark != @want }
              .map { |item| finding(item) }
          end

          private

          def finding(item)
            Finding.new(item.line, nil, "bullet #{item.mark} must be #{@want}")
          end
        end
      end
    end
  end
end
