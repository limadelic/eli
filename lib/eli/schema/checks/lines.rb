require_relative '../../output/fault'

module Eli
  module Schema
    module Checks
      class Lines
        Fault = Output::Fault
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

        def faults
          return [] if @document.size <= @max

          [Fault.new(@max + 1, nil, "lines #{@document.size} > #{@max}")]
        end
      end
    end
  end
end
