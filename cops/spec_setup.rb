module RuboCop
  module Cop
    module Eli
      class SpecSetup < RuboCop::Cop::Base
        MESSAGE = 'Setup in an example: %s is set here.'.freeze
        EXAMPLES = %i[it specify example].freeze
        ENV_MUTATORS = %i[store update delete replace].freeze
        INDEXES = %i[[] []=].freeze
        STUBS = %i[stub stub!].freeze
        ALLOWED = %i[expect verify pending skip].freeze

        def on_block(node)
          return unless EXAMPLES.include?(node.method_name) && node.body

          statements(node.body)[0...-1].each do |statement|
            check_bare(statement)
          end
        end

        def on_lvasgn(node)
          check_set(node, node.children.first)
        end
        alias on_ivasgn on_lvasgn
        alias on_gvasgn on_lvasgn
        alias on_cvasgn on_lvasgn

        def on_casgn(node)
          check_set(node, node.children[1])
        end

        def on_send(node)
          return unless set_send?(node)

          check_send(node, name_of(node))
        end
        alias on_csend on_send

        def on_or_asgn(node)
          target = node.children.first
          check_send(target, name_of(target)) if target.call_type?
        end
        alias on_op_asgn on_or_asgn

        private

        def statements(body)
          body.begin_type? ? body.children : [body]
        end

        def check_bare(node)
          call = node.block_type? ? node.send_node : node
          return unless call.send_type? && call.receiver.nil?
          return if ALLOWED.include?(call.method_name) || set_send?(call)

          add_offense(call, message: format(MESSAGE, call.method_name))
        end

        def check_set(node, name)
          return unless in_example?(node)

          add_offense(node, message: format(MESSAGE, name))
        end

        def check_send(node, name)
          return unless env?(node) || in_example?(node)

          add_offense(node, message: format(MESSAGE, name))
        end

        def set_send?(node)
          node.method_name == :instance_variable_set ||
            node.assignment_method? || env_mutator?(node) || stub?(node)
        end

        def env_mutator?(node)
          env?(node) && ENV_MUTATORS.include?(node.method_name)
        end

        def stub?(node)
          node.receiver.nil? && STUBS.include?(node.method_name)
        end

        def env?(node)
          rec = node.receiver
          rec&.const_type? && rec.const_name == 'ENV'
        end

        def name_of(node)
          return node.source if node.method_name == :instance_variable_set
          return node.source if stub?(node)
          return index_name(node) if INDEXES.include?(node.method_name)

          "#{node.receiver.source}.#{node.method_name.to_s.chomp('=')}"
        end

        def index_name(node)
          "#{node.receiver.source}[#{keys(node).map(&:source).join(', ')}]"
        end

        def keys(node)
          node.method_name == :[]= ? node.arguments[0...-1] : node.arguments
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
