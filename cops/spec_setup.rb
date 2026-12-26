module RuboCop
  module Cop
    module Eli
      class SpecSetup < RuboCop::Cop::Base
        MESSAGE = 'Setup in an example: %s is set here.'.freeze
        EXAMPLES = %i[it specify example].freeze

        def on_lvasgn(node)
          return unless in_example?(node)

          add_offense(node, message: format(MESSAGE, node.children.first))
        end

        private

        def in_example?(node)
          node.each_ancestor(:block).any? do |block|
            EXAMPLES.include?(block.method_name)
          end
        end
      end
    end
  end
end
