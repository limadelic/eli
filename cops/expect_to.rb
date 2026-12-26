module RuboCop
  module Cop
    module Eli
      class ExpectTo < RuboCop::Cop::Base
        MATCHERS = %i[to not_to to_not].freeze
        MESSAGE = 'Expect statement is over %d characters; ' \
                  '.to must start its own line.'.freeze

        def on_send(node)
          check(node) if matcher?(node)
        end

        private

        def matcher?(node)
          MATCHERS.include?(node.method_name) && expect?(node.receiver)
        end

        def expect?(node)
          node = node.send_node if node&.block_type?
          node&.send_type? && node.method?(:expect) && node.receiver.nil?
        end

        def check(node)
          return if unjoinable?(node) || own_line?(node) || wrapped?(node)
          return unless long?(node)

          add_offense(node, message: format(MESSAGE, max))
        end

        def wrapped?(node)
          node.receiver.multiline?
        end

        def unjoinable?(node)
          node.each_node.any? { |child| split?(child) }
        end

        def split?(child)
          multi_block?(child) || heredoc?(child)
        end

        def multi_block?(child)
          child.block_type? && child.multiline?
        end

        def heredoc?(child)
          child.loc.respond_to?(:heredoc_body)
        end

        def own_line?(node)
          dot = node.loc.dot
          processed_source.lines[dot.line - 1][0...dot.column].strip.empty?
        end

        def long?(node)
          node.source_range.column + one_line(node.source).length > max
        end

        def one_line(text)
          tight(text).gsub(/\s*\n\s*/, ' ')
        end

        def tight(text)
          text.gsub(/(?<=[(\[{])\s*\n\s*|\s*\n\s*(?=[.)\]}])/, '')
        end

        def max
          cop_config['Max']
        end
      end
    end
  end
end
