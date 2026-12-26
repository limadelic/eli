module RuboCop
  module Cop
    module Eli
      class TwinArgument < RuboCop::Cop::Base
        MESSAGE = 'Same argument twice: %s.'.freeze
        SKIP = %i[hash block_pass splat].freeze

        def on_send(node)
          twins(node)
        end

        def on_csend(node)
          twins(node)
        end

        private

        def twins(node)
          args = node.arguments.reject { |arg| SKIP.include?(arg.type) }
          args.each_with_index do |arg, i|
            next unless args[0...i].any? { |prev| prev.source == arg.source }

            add_offense(arg, message: format(MESSAGE, arg.source))
          end
        end
      end
    end
  end
end
