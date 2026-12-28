require_relative 'stub_target'

module RuboCop
  module Cop
    module Eli
      class RealObject < RuboCop::Cop::Base
        include StubTarget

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
          return unless rec&.const_type? && real?(rec, node.method_name)

          add_offense(node, message: format(MESSAGE, name_of(rec), subject))
        end

        def check_args(node)
          rec = node.receiver
          return unless rec && target_ref?(rec)

          node.arguments.select { |arg| real_arg?(arg) }.each do |arg|
            add_offense(arg, message: format(MESSAGE, name_of(arg), subject))
          end
        end

        def real_arg?(arg)
          arg.const_type? && real?(arg) && !stubbed.include?(name_of(arg))
        end

        def real?(const, method = nil)
          ours?(const) && name_of(const) != subject &&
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

        def door(const, method)
          return unless method

          "#{name_of(const)}::#{method.to_s.split('_').map(&:capitalize).join}"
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
          name = node.source.delete_prefix('::')
          lexical(name).find { |full| lib?(full) } || name
        end

        def lexical(name)
          outer = spaces
          outer.size.downto(0).map { |k| [*outer.first(k), name].join('::') }
        end

        def spaces
          return [] unless described

          mods = described.each_ancestor(:module, :class)
          mods.map { |mod| mod.identifier.source }.reverse
        end

        def lib?(full)
          parts = full.split('::').map { |part| snake(part) }
          path = File.join(base, 'lib', *parts)
          File.exist?("#{path}.rb") || File.directory?(path)
        end

        def snake(part)
          part.gsub(/([a-z\d])([A-Z])/, '\1_\2').downcase
        end

        def base
          File.dirname(config.loaded_path)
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
