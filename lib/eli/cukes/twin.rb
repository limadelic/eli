require_relative '../output/finding'
require_relative 'silent'

module Eli
  module Cukes
    class Twin
      Finding = Output::Finding

      def initialize(scenarios)
        @scenarios = scenarios
      end

      def findings
        seen = {}
        live.filter_map do |scenario|
          twin = seen[key(scenario)] ||= scenario
          finding(scenario, twin) unless twin.equal?(scenario)
        end
      end

      private

      def live
        @scenarios.reject do |scenario|
          scenario.background || Silent.silent?(scenario)
        end
      end

      def key(scenario)
        [steps(scenario), scenario.examples]
      end

      def steps(scenario)
        scenario.steps.map { |step| [step.text, step.output.map(&:text)] }
      end

      def finding(scenario, twin)
        text = "same steps and output as line #{twin.line}, " \
               'show what is different'
        Finding.new(scenario.line, nil, text)
      end
    end
  end
end
