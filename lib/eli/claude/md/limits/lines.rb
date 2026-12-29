require_relative '../../../output/finding'

module Eli
  module Claude
    module Md
      module Limits
        class Lines
          Finding = Output::Finding
          def self.whole?
            true
          end

          def self.keys(_value)
            :number
          end

          def initialize(document, max)
            @document = document
            @max = max
          end

          def findings
            return [] if @document.size <= @max

            [Finding.new(@max + 1, nil, "lines #{@document.size} > #{@max}")]
          end
        end
      end
    end
  end
end
