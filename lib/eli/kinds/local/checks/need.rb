module Eli
  module Kinds
    module Local
      module Checks
        class Need < Check
          def initialize(key)
            super(nil)
            @key = key
          end

          def wide? = true

          def hits(rows)
            return [] if lines(rows, @key).any? || heading_only?(rows)

            [Hit.new(line: 1, id: "local/#{@key}", text: advice)]
          end

          private

          def heading_only?(rows)
            rows.size == 1 && rows.first.heading?
          end

          def advice
            "needs a #{@key} line, add \"- #{@key}: <words>\" to \"## Rules\""
          end
        end
      end
    end
  end
end
