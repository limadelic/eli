module RuboCop
  module Cop
    module Eli
      module Expand
        def self.hit?(rules, node)
          Array(rules[:expand]).include?(node.method_name.to_s) && !pure?(node)
        end

        def self.pure?(node)
          path, based = parts(node)
          based && plain?(path)
        end

        def self.parts(node)
          return [node.first_argument, node.arguments.size > 1] if file?(node)

          rec = node.receiver
          return [rec.first_argument, node.arguments.any?] if pathname?(rec)

          [nil, false]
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
          head = node&.dstr_type? ? node.children.first : node
          head&.str_type? && !head.value.start_with?('~')
        end
      end
    end
  end
end
