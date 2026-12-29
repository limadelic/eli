require_relative '../../../schema/fault'

module Eli
  module Kinds
    module Claude
      module Agent
        class Chars
          Fault = Schema::Fault
          Text = Md::Reader::Text
          def initialize(body, max)
            @body = body
            @max = max
          end

          def faults
            @body.steps.filter_map do |step|
              count = size(step)
              fault(step, count) if count > @max
            end
          end

          private

          def size(step)
            Text.squeeze(Table.plain(step)).size
          end

          def fault(step, count)
            Fault.new(step.line, nil, advice(count))
          end

          def advice(count)
            "step #{count} > #{@max}, cut #{count - @max}"
          end
        end
      end
    end
  end
end
