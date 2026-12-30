module RuboCop
  module Cop
    module Eli
      class TrivialNew < RuboCop::Cop::Base
        MSG = '`%{name}` only wraps `%{call}`; call `%{call}`'.freeze
        PARAMS = {
          arg: :lvar, restarg: :splat, kwarg: :key,
          kwrestarg: :kwsplat, blockarg: :block, forward_arg: :fwd
        }.freeze
        WRAPS = {
          splat: :splat, block_pass: :block, kwsplat: :kwsplat,
          forwarded_restarg: :splat, forwarded_kwrestarg: :kwsplat
        }.freeze

        def on_def(node)
          call = call_of(node)
          add_offense(node, message: message(node, call)) if call
        end
        alias on_defs on_def

        private

        def call_of(node)
          body = node.body
          return unless body&.send_type? && body.method?(:new)
          return if node.method_name == :initialize
          return unless given_all?(params(node), shapes(body))

          class_call(node, body.receiver)
        end

        def given_all?(params, shapes)
          params.size == shapes.size &&
            params.zip(shapes).all? { |par, shape| given?(par, shape) }
        end

        def given?(param, shape)
          return param == shape unless keyed?(shape)

          %i[lvar key].include?(param.first) && param.last == shape.last
        end

        def keyed?(shape)
          shape.is_a?(Array) && shape.first == :key
        end

        def class_call(node, recv)
          return "#{recv.source}.new" if recv&.const_type?
          return unless node.defs_type?
          return 'new' unless recv

          'self.class.new' if recv.source == 'self.class'
        end

        def message(node, call)
          format(MSG, name: node.method_name, call:)
        end

        def params(node)
          node.arguments.map do |arg|
            [PARAMS.fetch(arg.type, :bad), arg.children.first]
          end
        end

        def shapes(body)
          body.arguments.flat_map { |arg| arg_shapes(arg) }
        end

        def arg_shapes(arg)
          return [shape(arg)] unless arg.hash_type? && !arg.braces?

          arg.children.map { |child| shape(child) }
        end

        def shape(node)
          return [:fwd, nil] if node.forwarded_args_type?
          return keyword(node) if node.pair_type?
          return wrap(node) if WRAPS.key?(node.type)

          node.lvar_type? ? [:lvar, node.children.first] : node
        end

        def keyword(pair)
          label, value = pair.children
          return pair unless value.lvar_type?
          return pair unless value.children.first == label.children.first

          [:key, label.children.first]
        end

        def wrap(node)
          inner = node.children.first
          return [WRAPS[node.type], nil] unless inner

          inner.lvar_type? ? [WRAPS[node.type], inner.children.first] : node
        end
      end
    end
  end
end
