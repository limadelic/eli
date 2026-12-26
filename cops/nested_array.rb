module RuboCop
  module Cop
    module Eli
      class NestedArray < RuboCop::Cop::Base
        MESSAGE = 'Array in an array as argument; give it a name.'.freeze

        def on_send(node)
          nested(node)
        end

        def on_csend(node)
          nested(node)
        end

        private

        def nested(node)
          node.arguments.each do |arg|
            next unless arg.array_type? && arg.values.any?(&:array_type?)

            add_offense(arg, message: MESSAGE)
          end
        end
      end
    end
  end
end
