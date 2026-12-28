require_relative 'stub_target'
require_relative 'door'

module RuboCop
  module Cop
    module Eli
      class RealObject < RuboCop::Cop::Base
        include StubTarget
        include Door

        MESSAGE = 'Real %s in the spec of %s; mock it with rr.'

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
          return unless rec && const?(rec) && !free?(node)
          return unless real?(rec, node.method_name)

          add_offense(node, message: text(rec, node))
        end

        def text(const, node)
          format(MESSAGE, name_of(const), subject(node))
        end

        def check_args(node)
          rec = node.receiver
          return unless rec && target_ref?(rec)

          node.arguments.select { |arg| real_arg?(arg) }.each do |arg|
            add_offense(arg, message: text(arg, node))
          end
        end

        def real_arg?(arg)
          arg.const_type? && real?(arg) && !stubbed.include?(name_of(arg))
        end

        def real?(const, method = nil)
          ours?(const) && name_of(const) != subject(const) &&
            !value?(const, method) && !listed?(const, method)
        end

        def ours?(const)
          ours = cop_config['Ours']
          !ours.nil? && name_of(const).start_with?("#{ours}::")
        end

        def value?(const, method)
          nested?(const) && const.children.last.to_s.match?(/\A[A-Z0-9_]+\z/) &&
            method != :new
        end

        def nested?(const)
          name_of(const).delete_prefix("#{cop_config['Ours']}::").include?('::')
        end

        def listed?(const, method = nil)
          values = cop_config.fetch('Values', [])
          (values & [name_of(const), door(const, method)]).any?
        end

        def stubbed
          calls(:stub, :mock).filter_map do |node|
            arg = node.first_argument
            name_of(arg) if arg&.const_type?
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
          return door(node.receiver, node.method_name) if free?(node)

          name = node.source.delete_prefix('::')
          lexical(name, node).find { |full| lib?(full) } || name
        end

        def lexical(name, node)
          outer = spaces(node)
          outer.size.downto(0).map { |k| [*outer.first(k), name].join('::') }
        end

        def spaces(node)
          return [] unless described(node)

          mods = described(node).each_ancestor(:module, :class)
          mods.map { |mod| mod.identifier.source }.reverse
        end

        def lib?(full)
          path = path_of(full)
          File.exist?("#{path}.rb") || File.directory?(path)
        end

        def base
          File.dirname(config.loaded_path)
        end

        def subject(node)
          arg = described(node)&.first_argument
          arg&.const_type? ? name_of(arg) : 'this file'
        end

        def described(node)
          blocks = node.each_ancestor(:block).map(&:send_node)
          blocks.select { |send| describe?(send) }.last ||
            sends.find { |send| describe?(send) }
        end

        def describe?(node)
          node.method?(:describe) &&
            (node.receiver.nil? || node.receiver.source == 'RSpec')
        end
      end
    end
  end
end
