require_relative 'ports'
require_relative 'test_use'
require_relative 'taken'
require_relative 'row'
require_relative 'adapters'

module RuboCop
  module Cop
    module Eli
      class Port < RuboCop::Cop::Base
        MESSAGE = '%s port: %s outside its adapter.'
        DOUBLE = 'port %s has two adapters in lib, keep one'

        def on_new_investigation
          @own = nil
          doubled
        end

        def on_send(node)
          return if own?(node)

          key = key_of(node.receiver)
          table.each do |port, rules|
            report(port, node, thing(node)) if Row.hit?(rules, node, key)
          end
        end

        alias on_csend on_send

        def on_xstr(node)
          table.each do |port, rules|
            report(port, node, 'backticks') if Row.calls?(rules, :bare, :`)
          end
        end

        def on_const(node)
          return if free?(node)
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
          rules[:consts].key?(name) || nested?(rules, name) ||
            (rules[:values].include?(name) && Taken.bound(node))
        end

        def nested?(rules, name)
          Array(rules[:under]).any? { |space| name.start_with?("#{space}::") }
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

        def free?(node)
          receiver?(node) || scope?(node) || definition?(node) ||
            TestUse.test?(node)
        end

        def definition?(node)
          %i[class module].include?(node.parent&.type) &&
            node.parent.children.first.equal?(node)
        end

        def key_of(node)
          node&.source&.delete_prefix('::')
        end

        def report(port, node, thing)
          return if adapter?(port)

          add_offense(node, message: format(MESSAGE, port, thing))
        end

        def adapter?(port)
          files = Hash(cop_config['Adapters'])[port]
          Adapters.adapter?(config, processed_source.file_path, files)
        end

        def doubled
          file = processed_source.file_path
          Adapters.doubled(config, file, cop_config['Adapters']).each do |port|
            add_offense(first_line, message: format(DOUBLE, port))
          end
        end

        def first_line
          Parser::Source::Range.new(processed_source.buffer, 0, 0)
        end
      end
    end
  end
end
