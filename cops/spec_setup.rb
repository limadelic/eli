module RuboCop
  module Cop
    module Eli
      class SpecSetup < RuboCop::Cop::Base
        MESSAGE = 'Setup in an example: %s is set here.'.freeze
        EXAMPLES = %i[it specify example].freeze

        def on_lvasgn(node)
          check_set(node, node.children.first)
        end
        alias on_ivasgn on_lvasgn
        alias on_gvasgn on_lvasgn
        alias on_cvasgn on_lvasgn

        def on_casgn(node)
          check_set(node, node.children[1])
        end

        private

        def check_set(node, name)
          return unless in_example?(node)

          add_offense(node, message: format(MESSAGE, name))
        end

        def in_example?(node)
          scope = node.each_ancestor(:def, :defs, :block).find do |ancestor|
            !ancestor.block_type? || EXAMPLES.include?(ancestor.method_name)
          end
          scope&.block_type?
        end
      end
    end
  end
end
