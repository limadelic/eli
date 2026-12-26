module RuboCop
  module Cop
    module Eli
      class ExampleLength < RuboCop::Cop::Base
        EXAMPLES = %i[it specify example].freeze
        ERROR = 'Example has %d lines; the limit is %d.'.freeze
        INFO = 'Example has %d lines; more than %d is rare.'.freeze

        def on_block(node)
          return unless EXAMPLES.include?(node.method_name)

          check(node, length(node))
        end

        private

        def length(node)
          calculator = Metrics::Utils::CodeLengthCalculator
          calculator.new(node, processed_source).calculate
        end

        def check(node, lines)
          return too_long(node, lines) if lines > cop_config['Max']

          rare(node, lines) if lines > cop_config['Warn']
        end

        def too_long(node, lines)
          message = format(ERROR, lines, cop_config['Max'])
          add_offense(node, message: message, severity: :error)
        end

        def rare(node, lines)
          message = format(INFO, lines, cop_config['Warn'])
          add_offense(node, message: message, severity: :info)
        end
      end
    end
  end
end
