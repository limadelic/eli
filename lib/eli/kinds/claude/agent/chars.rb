require_relative '../../../claude/md/text'
require_relative '../../../output/finding'

module Eli
  module Kinds
    module Claude
      module Agent
        class Chars
          Finding = Output::Finding
          Text = Eli::Claude::Md::Text
          def initialize(body, max)
            @body = body
            @max = max
          end

          def findings
            @body.steps.filter_map do |step|
              count = size(step)
              finding(step, count) if count > @max
            end
          end

          private

          def size(step)
            Text.squeeze(Table.plain(step)).size
          end

          def finding(step, count)
            Finding.new(step.line, nil, advice(count))
          end

          def advice(count)
            "step #{count} > #{@max}, cut #{count - @max}"
          end
        end
      end
    end
  end
end
