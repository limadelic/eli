module Eli
  module Cukes
    Row = Struct.new(:line, :text, :command) do
      def self.all(scenarios)
        scenarios.flat_map(&:steps).flat_map do |step|
          rows = step.output.map { |line| new(line.line, line.text, false) }
          [new(step.line, step.text, step.command?), *rows]
        end
      end
    end
  end
end
