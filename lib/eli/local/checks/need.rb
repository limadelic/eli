module Eli
  module Local
    module Checks
      class Need < Check
        def initialize(key)
          super(nil)
          @key = key
        end

        def hits(rows)
          return [] if lines(rows, @key).any?

          [Hit.new(line: 1, id: "local/#{@key}", text: advice)]
        end

        private

        def advice
          "needs a #{@key} line, add \"- #{@key}: <words>\" to \"## Rules\""
        end
      end
    end
  end
end
