require_relative '../config/template'
require_relative 'row'
require_relative 'blank'
require_relative 'code'
require_relative 'json'
require_relative 'long'
require_relative 'silent'
require_relative 'twin'
require_relative 'shape'

module Eli
  module Cukes
    class Legible
      include Config
      PATH = File.expand_path('model/cukes.yml', __dir__)

      def initialize(scenarios, max = Template.new(PATH, Shape).value('long'))
        @scenarios = scenarios
        @max = max
      end

      def findings
        json = Json.new(@scenarios)
        code = json.findings + Code.new(plain(json.lines)).findings
        long = Long.new(plain(code.map(&:line)), @max).findings
        (code + long + others).sort_by(&:line)
      end

      private

      def rows = Row.all(@scenarios)

      def plain(lines)
        rows.reject { |row| lines.include?(row.line) }
      end

      def others
        Silent.new(@scenarios).findings + Twin.new(@scenarios).findings +
          Blank.new(@scenarios).findings
      end
    end
  end
end
