module RuboCop
  module Cop
    module Eli
      class RealObject < RuboCop::Cop::Base
        MESSAGE = 'Real %s in the spec of %s; mock it with rr.'

        def on_send(node)
          rec = node.receiver
          return unless rec&.const_type? && real?(rec, node)

          add_offense(node, message: format(MESSAGE, name_of(rec), subject))
        end
        alias on_csend on_send

        private

        def real?(rec, node)
          ours?(rec) && name_of(rec) != subject &&
            !value?(rec, node) && !listed?(rec)
        end

        def ours?(rec)
          ours = cop_config['Ours']
          !ours.nil? && name_of(rec).start_with?("#{ours}::")
        end

        def value?(rec, node)
          rec.children.last.to_s.match?(/\A[A-Z0-9_]+\z/) &&
            node.method_name != :new
        end

        def listed?(rec)
          cop_config.fetch('Values', []).include?(name_of(rec))
        end

        def name_of(node)
          node.source.delete_prefix('::')
        end

        def subject
          arg = described&.first_argument
          arg&.const_type? ? name_of(arg) : 'this file'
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
