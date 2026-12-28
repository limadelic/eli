require_relative 'ports'

module RuboCop
  module Cop
    module Eli
      class Port < RuboCop::Cop::Base
        MESSAGE = '%s port: %s outside its adapter.'
        TESTS = %w[is_a? kind_of? instance_of?].freeze

        def on_new_investigation
          @own = nil
        end

        def on_send(node)
          return if own?(node)

          Ports::TABLE.each do |port, rules|
            report(port, node, thing(node)) if hits?(rules, node)
          end
        end

        def on_xstr(node)
          Ports::TABLE.each do |port, rules|
            report(port, node, 'backticks') if calls?(rules, 'bare', :`)
          end
        end

        def on_const(node)
          return if receiver?(node) || scope?(node) || test?(node)

          Ports::TABLE.each do |port, rules|
            names = rules[:consts].keys + rules[:values]
            report(port, node, node.source) if names.include?(key_of(node))
          end
        end

        alias on_gvar on_const

        private

        def own?(node)
          node.receiver.nil? && own_names.include?(node.method_name)
        end

        def own_names
          @own ||= processed_source.ast.each_node(:def).map(&:method_name)
        end

        def hits?(rules, node)
          key = key_of(node.receiver)
          const_hit?(rules, key, node.method_name) ||
            calls?(rules, key || 'bare', node.method_name) ||
            chained?(rules, node)
        end

        def chained?(rules, node)
          rules[:chains].any? do |name, rule|
            !rule.values.flatten.include?(node.method_name.to_s) &&
              chain?(name, rule[:keep], node.receiver)
          end
        end

        def chain?(name, keep, node)
          return false unless node&.send_type?

          start?(name, node) ||
            keep.include?(node.method_name.to_s) &&
              chain?(name, keep, node.receiver)
        end

        def start?(name, node)
          node.method_name.to_s == name && node.receiver.nil? ||
            key_of(node.receiver) == name && node.method?(:new)
        end

        def test?(node)
          case node.parent&.type
          when :send then TESTS.include?(node.parent.method_name.to_s)
          when :when then !node.equal?(node.parent.children.last)
          when :array then rescued?(node.parent)
          end
        end

        def rescued?(list)
          resbody = list.parent
          resbody&.resbody_type? && list.equal?(resbody.children.first)
        end

        def const_hit?(rules, key, method)
          pure = rules[:consts][key]
          pure && !pure.include?(method.to_s)
        end

        def calls?(rules, key, method)
          Array(rules[:calls][key]).include?(method.to_s)
        end

        def thing(node)
          return 'backticks' if node.method?(:`)

          rec = node.receiver
          rec ? "#{rec.source}.#{node.method_name}" : node.method_name.to_s
        end

        def receiver?(node)
          node.parent&.send_type? && node.parent.receiver.equal?(node)
        end

        def scope?(node)
          node.parent&.const_type? && node.parent.children.first.equal?(node)
        end

        def key_of(node)
          node&.source&.delete_prefix('::')
        end

        def report(port, node, thing)
          return if adapter?(port)

          add_offense(node, message: format(MESSAGE, port, thing))
        end

        def adapter?(port)
          path = config.path_relative_to_config(processed_source.file_path)
          globs(port).any? do |glob|
            File.fnmatch?(glob, path, File::FNM_PATHNAME)
          end
        end

        def globs(port)
          Array(Hash(cop_config['Adapters'])[port])
        end
      end
    end
  end
end
