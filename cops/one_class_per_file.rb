module RuboCop
  module Cop
    module Eli
      class OneClassPerFile < RuboCop::Cop::Base
        MSG = 'One class or module per file.'

        def on_new_investigation
          return unless processed_source.ast

          definitions = processed_source.ast.each_node(:class, :module)
          definitions.reject { |node| namespace?(node) }.drop(1).each do |node|
            add_offense(node.loc.name, message: MSG)
          end
        end

        private

        def namespace?(node)
          return false if node.body.nil? || subclass?(node)

          kids = children(node.body)
          kids.any? { |child| definition?(child) } &&
            kids.all? { |child| definition?(child) || door?(child) }
        end

        def subclass?(node) = node.class_type? && node.parent_class

        def definition?(child)
          child.class_type? || child.module_type?
        end

        def door?(child)
          child.defs_type? && child.receiver.self_type? &&
            child.endless? && child.single_line?
        end

        def children(body)
          body.begin_type? ? body.children : [body]
        end
      end
    end
  end
end
