module RuboCop
  module Cop
    module Eli
      module Chain
        OBJECT = %w[
          == != hash eql? inspect is_a? nil? dup then tap freeze
        ].freeze

        def self.hit?(rules, node)
          return false if OBJECT.include?(node.method_name.to_s)

          rules[:chains].any? do |name, rule|
            !rule.values.flatten.include?(node.method_name.to_s) &&
              chain?(name, rule[:keep], node.receiver)
          end
        end

        def self.chain?(name, keep, node)
          return false unless node&.call_type?

          start?(name, node) ||
            keep.include?(node.method_name.to_s) &&
              chain?(name, keep, node.receiver)
        end

        def self.start?(name, node)
          node.method_name.to_s == name && node.receiver.nil? ||
            node.receiver&.source&.delete_prefix('::') == name &&
              node.method?(:new)
        end
      end
    end
  end
end
