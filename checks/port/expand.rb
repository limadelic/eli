module RuboCop
  module Cop
    module Eli
      module Expand
        def self.hit?(rules, node)
          return false unless node.receiver

          Array(rules[:expand]).include?(node.method_name.to_s) && !pure?(node)
        end

        def self.pure?(node)
          path, base = parts(node)
          base && plain?(path) && (dir?(base) || plain?(base))
        end

        def self.dir?(node)
          node.source == '__dir__'
        end

        def self.parts(node)
          return [node.first_argument, node.arguments[1]] if file?(node)

          rec = node.receiver
          return [rec.first_argument, node.first_argument] if pathname?(rec)

          [nil, nil]
        end

        def self.file?(node)
          node.receiver&.source&.delete_prefix('::') == 'File'
        end

        def self.pathname?(node)
          node&.call_type? &&
            ((node.method?(:Pathname) && node.receiver.nil?) ||
              (node.method?(:new) && node.receiver&.source == 'Pathname'))
        end

        def self.plain?(node)
          !tilde?(node) && head(node)&.str_type?
        end

        def self.tilde?(node)
          text = head(node)
          text&.str_type? && text.value.start_with?('~')
        end

        def self.head(node)
          node&.dstr_type? ? node.children.first : node
        end
      end
    end
  end
end
