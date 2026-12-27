module RuboCop
  module Cop
    module Eli
      class RealObject < RuboCop::Cop::Base
        MESSAGE = 'Real %s in the spec of %s; mock it with rr.'
        STUB_MESSAGE = 'Stub of the object under test: %s; ' \
                       'mock its deps with rr.'
        STUBS = %i[stub mock dont_allow proxy any_instance_of].freeze

        def on_new_investigation
          @sends = nil
        end

        def on_send(node)
          check_call(node)
          check_args(node)
          check_stub(node)
        end
        alias on_csend on_send

        private

        def check_call(node)
          rec = node.receiver
          return unless rec&.const_type? && real?(rec, node.method_name)

          add_offense(node, message: format(MESSAGE, name_of(rec), subject))
        end

        def check_args(node)
          return unless target?(node.receiver)

          node.arguments.select { |arg| real_arg?(arg) }.each do |arg|
            add_offense(arg, message: format(MESSAGE, name_of(arg), subject))
          end
        end

        def check_stub(node)
          arg = node.first_argument
          return unless node.receiver.nil? && STUBS.include?(node.method_name)
          return unless arg && target_ref?(arg)

          add_offense(node, message: format(STUB_MESSAGE, arg.source))
        end

        def real_arg?(arg)
          arg.const_type? && real?(arg) && !stubbed.include?(name_of(arg))
        end

        def real?(const, method = nil)
          ours?(const) && name_of(const) != subject &&
            !value?(const, method) && !listed?(const)
        end

        def ours?(const)
          ours = cop_config['Ours']
          !ours.nil? && name_of(const).start_with?("#{ours}::")
        end

        def value?(const, method)
          const.children.last.to_s.match?(/\A[A-Z0-9_]+\z/) && method != :new
        end

        def listed?(const)
          cop_config.fetch('Values', []).include?(name_of(const))
        end

        def target?(rec)
          rec&.send_type? && rec.method_name == :described_class ||
            rec&.const_type? && name_of(rec) == subject
        end

        def target_ref?(arg)
          target?(arg) || ref?(arg)
        end

        def ref?(arg)
          arg.send_type? && arg.receiver.nil? && arg.arguments.empty? &&
            (names + [:subject]).include?(arg.method_name)
        end

        def stubbed
          calls(:stub, :mock).filter_map do |node|
            arg = node.first_argument
            name_of(arg) if arg&.const_type?
          end
        end

        def names
          calls(:subject).filter_map do |node|
            arg = node.first_argument
            arg.value if arg&.sym_type?
          end
        end

        def calls(*wanted)
          sends.select do |node|
            node.receiver.nil? && wanted.include?(node.method_name)
          end
        end

        def sends
          @sends ||= processed_source.ast.each_node(:send).to_a
        end

        def name_of(node)
          node.source.delete_prefix('::')
        end

        def subject
          arg = described&.first_argument
          arg&.const_type? ? name_of(arg) : 'this file'
        end

        def described
          sends.find { |node| describe?(node) }
        end

        def describe?(node)
          node.method?(:describe) &&
            (node.receiver.nil? || node.receiver.source == 'RSpec')
        end
      end
    end
  end
end
