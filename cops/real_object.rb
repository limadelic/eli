module RuboCop
  module Cop
    module Eli
      class RealObject < RuboCop::Cop::Base
        MESSAGE = 'Real %s in the spec of %s; mock it with rr.'
        OURS = 'Eli::'.freeze

        def on_send(node)
          rec = node.receiver
          return unless rec&.const_type? && real?(rec)

          add_offense(node, message: format(MESSAGE, name_of(rec), subject))
        end
        alias on_csend on_send

        private

        def real?(rec)
          name_of(rec).start_with?(OURS) && name_of(rec) != subject
        end

        def name_of(node)
          node.source.delete_prefix('::')
        end

        def subject
          arg = described&.first_argument
          arg ? name_of(arg) : 'this file'
        end

        def described
          processed_source.ast.each_node(:send).find { |node| describe?(node) }
        end

        def describe?(node)
          node.method?(:describe) &&
            (node.receiver.nil? || node.receiver.source == 'RSpec')
        end
      end
    end
  end
end
