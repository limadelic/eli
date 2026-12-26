module RuboCop
  module Cop
    module Eli
      class HandStub < RuboCop::Cop::Base
        MESSAGE = 'Hand-made stub: %s; use stub, mock or dont_allow of rr.'
        FACTORIES = %w[
          Class.new Module.new Struct.new OpenStruct.new Data.define
        ].freeze
        CALLABLE = %w[lambda proc Proc.new].freeze
        LETS = %i[let let!].freeze

        def on_send(node)
          return unless stub_call?(node)

          report(node, call_name(node))
        end

        def on_block(node)
          return unless callable?(node) && (let_body?(node) || argument?(node))

          report(node, node.lambda? ? 'lambda' : call_name(node.send_node))
        end

        def on_class(node)
          report(node, "class #{node.identifier.source}")
        end

        def on_module(node)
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

        def report(node, name)
          add_offense(node, message: format(MESSAGE, name))
        end

        def call_name(node)
          rec = node.receiver
          return "#{rec.const_name}.#{node.method_name}" if rec&.const_type?

          node.method_name.to_s
        end

        def stub_call?(node)
          FACTORIES.include?(call_name(node)) ||
            node.method?(:define_singleton_method)
        end

        def callable?(node)
          node.lambda? || CALLABLE.include?(call_name(node.send_node))
        end

        def let_body?(node)
          parent = node.parent
          parent&.block_type? && LETS.include?(parent.method_name) &&
            parent.body == node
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
