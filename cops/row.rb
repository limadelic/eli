require_relative 'chain'

module RuboCop
  module Cop
    module Eli
      module Row
        def self.hit?(rules, node, key)
          name = node.method_name
          const_hit?(rules, key, name) || calls?(rules, key || :bare, name) ||
            empty_hit?(rules, key, node) || tilde_hit?(rules, key, node) ||
            path_hit?(rules, node) || Chain.hit?(rules, node)
        end

        def self.const_hit?(rules, key, method)
          pure = rules[:consts][key]
          pure && !pure.include?(method.to_s)
        end

        def self.calls?(rules, key, method)
          Array(rules[:calls][key]).include?(method.to_s)
        end

        def self.empty_hit?(rules, key, node)
          node.arguments.empty? &&
            Array(rules.fetch(:empty, {})[key]).include?(node.method_name.to_s)
        end

        def self.tilde_hit?(rules, key, node)
          Array(rules.fetch(:tilde, {})[key]).include?(node.method_name.to_s) &&
            tilde?(node.arguments)
        end

        def self.path_hit?(rules, node)
          names = Array(rules.fetch(:tilde, {})['Pathname'])
          names.include?(node.method_name.to_s) && pathname?(node.receiver) &&
            tilde?(node.receiver.arguments)
        end

        def self.pathname?(node)
          node&.call_type? && (node.method?(:Pathname) && node.receiver.nil? ||
            node.method?(:new) && node.receiver&.source == 'Pathname')
        end

        def self.tilde?(args)
          args.any? { |arg| arg.str_type? && arg.value.start_with?('~') }
        end
      end
    end
  end
end
