module RuboCop
  module Cop
    module Eli
      module Taken
        def self.ports(ast, node, key)
          seen = calls(ast, node)
          ports = matching { |rules| hit?(rules, key, seen) }
          return ports unless ports.empty?

          matching { |rules| rules[:values].include?(key) }
        end

        def self.matching
          Ports::TABLE.filter_map { |port, rules| port if yield(rules) }
        end

        def self.hit?(rules, key, seen)
          seen.any? { |m| Array(rules[:calls][key]).include?(m.to_s) }
        end

        def self.calls(ast, node)
          names = names(ast, node)
          ast.each_node(:send, :csend).filter_map do |send|
            send.method_name if names.include?(holder(send.receiver))
          end
        end

        def self.names(ast, node)
          base = bound(node)
          return [] unless base

          ["@#{base}", base, *ivars(ast, base)]
        end

        def self.ivars(ast, base)
          ast.each_node(:ivasgn).filter_map do |asgn|
            asgn.children.first.to_s if holder(asgn.children[1]) == base
          end
        end

        def self.bound(node)
          parent = node.parent
          case parent&.type
          when :pair then pair_name(parent, node)
          when :optarg, :kwoptarg, :lvasgn, :ivasgn then var_name(parent)
          end
        end

        def self.var_name(node)
          node.children.first.to_s.delete_prefix('@')
        end

        def self.pair_name(pair, node)
          pair.key.value.to_s if pair.key.sym_type? && pair.value.equal?(node)
        end

        def self.holder(node)
          node.children.first.to_s if node&.lvar_type? || node&.ivar_type?
        end
      end
    end
  end
end
