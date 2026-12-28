module RuboCop
  module Cop
    module Eli
      class HandStub < RuboCop::Cop::Base
        MESSAGE = 'Hand-made stub: %s; use stub, mock or dont_allow of rr.'
        FACTORIES = %w[
          Class.new Module.new Struct.new OpenStruct.new Data.define
          Minitest::Mock.new RSpec::Mocks::Double.new
          RSpec::Mocks::InstanceVerifyingDouble.new
          RSpec::Mocks::ClassVerifyingDouble.new
        ].freeze
        DOUBLES = %w[
          double instance_double class_double object_double spy instance_spy
          class_spy receive receive_messages receive_message_chain
          have_received allow allow_any_instance_of expect_any_instance_of
          stub_const
        ].freeze
        CALLABLE = %w[proc Proc.new].freeze
        LETS = %i[let let!].freeze

        def on_new_investigation
          @lines = Set.new
        end

        def on_send(node)
          return unless stub_call?(node)

          report(node, call_name(node))
        end

        def on_block(node)
          return unless callable?(node) && (let_body?(node) || argument?(node))

          report(node, node.lambda? ? 'lambda' : call_name(node.send_node))
        end
        alias on_numblock on_block

        def on_class(node)
          return unless described?
          return if spec_class?(node)

          report(node, "class #{node.identifier.source}")
        end

        def on_module(node)
          return unless described?
          return if specs?(node)

          report(node, "module #{node.identifier.source}")
        end

        def on_sclass(node)
          object = node.children.first
          return if object.self_type?

          report(node, "class << #{object.source}")
        end

        def on_defs(node)
          return if node.receiver.self_type?

          report(node, "def #{node.receiver.source}.#{node.method_name}")
        end

        private

        def described?
          processed_source.ast.each_node(:send).any? do |node|
            node.method?(:describe)
          end
        end

        def specs?(node)
          list = parts(node)
          list.any? && list.all? { |part| spec_part?(part) }
        end

        def parts(node)
          body = node.body
          return [] unless body

          body.begin_type? ? body.children : [body]
        end

        def spec_class?(node)
          !node.parent_class && node.each_ancestor(:block).none? &&
            specs?(node)
        end

        def spec_part?(part)
          part.block_type? && part.send_node.method?(:describe) ||
            part.module_type? && specs?(part) ||
            part.class_type? && spec_class?(part)
        end

        def report(node, name)
          return unless @lines.add?(node.first_line)

          add_offense(node, message: format(MESSAGE, name))
        end

        def call_name(node)
          rec = node.receiver
          return "#{rec.const_name}.#{node.method_name}" if rec&.const_type?

          node.method_name.to_s
        end

        def stub_call?(node)
          FACTORIES.include?(call_name(node)) ||
            node.method?(:define_singleton_method) ||
            node.method?(:instance_variable_set) ||
            (node.receiver.nil? && DOUBLES.include?(node.method_name.to_s))
        end

        def callable?(node)
          node.lambda? || CALLABLE.include?(call_name(node.send_node))
        end

        def let_body?(node)
          parent = node.parent
          parent&.block_type? && LETS.include?(parent.method_name)
        end

        def argument?(node)
          parent = node.parent
          parent&.send_type? && !parent.method?(:expect) &&
            parent.arguments.include?(node)
        end
      end
    end
  end
end
