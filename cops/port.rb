require_relative 'ports'
require_relative 'test_use'
require_relative 'taken'
require_relative 'chain'

module RuboCop
  module Cop
    module Eli
      class Port < RuboCop::Cop::Base
        MESSAGE = '%s port: %s outside its adapter.'

        def on_new_investigation
          @own = nil
        end

        def on_send(node)
          return if own?(node)

          table.each do |port, rules|
            report(port, node, thing(node)) if hits?(rules, node)
          end
        end

        alias on_csend on_send

        def on_xstr(node)
          table.each do |port, rules|
            report(port, node, 'backticks') if calls?(rules, :bare, :`)
          end
        end

        def on_const(node)
          return if receiver?(node) || scope?(node) || TestUse.test?(node)
          return taken(node) if Ports::TAKEN.include?(key_of(node))

          table.each do |port, rules|
            report(port, node, node.source) if const?(rules, node)
          end
        end

        alias on_gvar on_const

        def on_gvasgn(node)
          name = node.children.first.to_s
          table.each do |port, rules|
            report(port, node, name) if named?(rules, name)
          end
        end

        private

        def table
          Ports::TABLE.slice(*(cop_config['Ports'] || Ports::TABLE.keys))
        end

        def own?(node)
          node.receiver.nil? && own_names.include?(node.method_name)
        end

        def own_names
          @own ||= processed_source.ast.each_node(:def).map(&:method_name)
        end

        def hits?(rules, node)
          key = key_of(node.receiver)
          const_hit?(rules, key, node.method_name) ||
            calls?(rules, key || :bare, node.method_name) ||
            empty_hit?(rules, key, node) ||
            Chain.hit?(rules, node)
        end

        def empty_hit?(rules, key, node)
          node.arguments.empty? &&
            Array(rules.fetch(:empty, {})[key]).include?(node.method_name.to_s)
        end

        def taken(node)
          key = key_of(node)
          ports = Taken.ports(processed_source.ast, node, key) & table.keys
          ports = ports.reject { |port| adapter?(port) }
          return if ports.empty?

          add_offense(node, message: format(MESSAGE, ports.join(' and '), key))
        end

        def named?(rules, name)
          (rules[:consts].keys + rules[:values]).include?(name)
        end

        def const?(rules, node)
          name = key_of(node)
          rules[:consts].key?(name) ||
            (rules[:values].include?(name) && Taken.bound(node))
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
          node.parent&.call_type? && node.parent.receiver.equal?(node)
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
          globs = Array(Hash(cop_config['Adapters'])[port])
          Port.adapter?(config, processed_source.file_path, globs)
        end

        def self.adapter?(config, file, globs)
          path = config.path_relative_to_config(file)
          globs.any? { |glob| File.fnmatch?(glob, path, File::FNM_PATHNAME) }
        end
      end
    end
  end
end
