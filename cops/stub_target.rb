module RuboCop
  module Cop
    module Eli
      module StubTarget
        STUB_MESSAGE = 'Stub of the object under test: %s; ' \
                       'mock its deps with rr.'
        STUBS = %i[stub mock dont_allow proxy any_instance_of].freeze
        DOUBLES = %i[stub mock].freeze

        private

        def check_stub(node)
          arg = node.first_argument
          return unless stub_call?(node) && arg && target_ref?(arg)

          add_offense(node, message: format(STUB_MESSAGE, arg.source))
        end

        def stub_call?(node)
          node.receiver.nil? && STUBS.include?(node.method_name) ||
            node.method?(:proxy) && double?(node.receiver)
        end

        def double?(rec)
          rec&.send_type? && rec.receiver.nil? && rec.arguments.empty? &&
            DOUBLES.include?(rec.method_name)
        end

        def target?(rec)
          rec&.send_type? && rec.method_name == :described_class ||
            rec&.const_type? && name_of(rec) == subject(rec)
        end

        def target_ref?(arg)
          target?(arg) || ref?(arg)
        end

        def ref?(arg)
          arg.send_type? && arg.receiver.nil? && arg.arguments.empty? &&
            (names + [:subject]).include?(arg.method_name)
        end

        def made?(node)
          node&.send_type? && node.method?(:new) && target?(node.receiver)
        end

        def made_block?(block)
          block&.block_type? && made?(block.body)
        end

        def lets
          calls(:let, :let!).filter_map do |node|
            arg = node.first_argument
            arg.value if arg&.sym_type? && made_block?(node.parent)
          end
        end

        def subjects
          calls(:subject).filter_map do |node|
            arg = node.first_argument
            arg.value if arg&.sym_type?
          end
        end

        def names
          subjects + lets
        end
      end
    end
  end
end
