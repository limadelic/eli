require_relative 'chain'

module RuboCop
  module Cop
    module Eli
      module Row
        def self.hit?(rules, node, key)
          name = node.method_name
          const_hit?(rules, key, name) || calls?(rules, key, name) ||
            empty_hit?(rules, key, node) || tilde_hit?(rules, key, node) ||
            path_hit?(rules, node) || any_hit?(rules, node) ||
            Chain.hit?(rules, node)
        end

        def self.unlisted?(rules, key, method)
          names = rules.fetch(:every, {})[key]
          !names.nil? && !names.include?(method.to_s)
        end

        def self.const_hit?(rules, key, method)
          pure = const_rule(rules, key)
          pure && !pure.include?(method.to_s)
        end

        def self.const_rule(rules, key)
          rules[:consts][key] || under_rule(rules, key)
        end

        def self.under_rule(rules, key)
          space = Array(rules[:under]).find do |name|
            key.to_s.start_with?("#{name}::")
          end
          rules[:consts][space] if space
        end

        def self.calls?(rules, key, method)
          Array(rules[:calls][key || :bare]).include?(method.to_s) ||
            unlisted?(rules, key, method)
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

        def self.any_hit?(rules, node)
          Array(rules[:any]).include?(node.method_name.to_s) && !seeded?(node)
        end

        def self.seeded?(node)
          pairs = node.arguments.select(&:hash_type?).flat_map(&:pairs)
          pairs.any? { |pair| pair.key.sym_type? && pair.key.value == :random }
        end

        def self.pathname?(node)
          node&.call_type? &&
            ((node.method?(:Pathname) && node.receiver.nil?) ||
              (node.method?(:new) && node.receiver&.source == 'Pathname'))
        end

        def self.tilde?(args)
          args.any? { |arg| arg.str_type? && arg.value.start_with?('~') }
        end
      end
    end
  end
end
