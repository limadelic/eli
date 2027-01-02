require_relative '../output/finding'

module Eli
  module Cukes
    class Silent
      Finding = Output::Finding
      TEXT = 'nothing is shown, add the output that proves it'

      def self.silent?(scenario)
        return false if scenario.background

        commands = scenario.steps.select(&:command?)
        commands.any? && commands.none? { |step| step.output.any? }
      end

      def initialize(scenarios)
        @scenarios = scenarios
      end

      def findings
        @scenarios.select { |scenario| Silent.silent?(scenario) }
          .map { |scenario| Finding.new(scenario.line, nil, TEXT) }
      end
    end
  end
end
