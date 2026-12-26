module RuboCop
  module Cop
    module Eli
      class ExpectText < RuboCop::Cop::Base
        MESSAGE = 'Glued text in an expect; compare plain text.'.freeze

        def on_dstr(node)
          return unless glued?(node) && in_expect?(node)
          return if node.each_ancestor(:dstr).any?

          add_offense(node, message: MESSAGE)
        end

        private

        def glued?(node)
          node.children.any?(&:begin_type?)
        end

        def in_expect?(node)
          node.each_ancestor.any? { |ancestor| expect_root?(ancestor) }
        end

        def expect_root?(node)
          node = node.send_node if node&.block_type?
          return false unless node&.send_type?

          (node.method?(:expect) && node.receiver.nil?) ||
            expect_root?(node.receiver)
        end
      end
    end
  end
end
