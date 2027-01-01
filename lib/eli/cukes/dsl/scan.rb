require 'prism'

module Eli
  module Cukes
    module Dsl
      class Scan
        include Prism
        Definition = Struct.new(:file, :line, :pattern, :plain)
        STEPS = %i[Given When Then And But].freeze
        PLAIN = [RegularExpressionNode, StringNode].freeze

        def initialize(file, code)
          @file = file
          @code = code
        end

        def definitions
          collect(Prism.parse(@code).value, [])
        end

        private

        def collect(node, found)
          found << definition(node) if step?(node)
          node.compact_child_nodes.each { |child| collect(child, found) }
          found
        end

        def step?(node)
          node.is_a?(CallNode) && bare?(node.receiver) &&
            STEPS.include?(node.name) && node.arguments && bound?(node)
        end

        def bound?(node) = node.block || node.arguments.arguments.size > 1

        def bare?(receiver) = receiver.nil? || receiver.is_a?(SelfNode)

        def definition(node)
          arg = node.arguments.arguments.first
          line = node.location.start_line
          Definition.new(@file, line, pattern(arg), PLAIN.include?(arg.class))
        end

        def pattern(arg)
          case arg
          when RegularExpressionNode then regex(arg)
          when StringNode then "\"#{text(arg.content_loc.slice)}\""
          else text(arg.slice)
          end
        end

        def regex(arg)
          flags = arg.closing[1..]
          body = text(arg.content_loc.slice)
          return body if flags.empty? && !body.start_with?('"', '/')

          "/#{body}/#{flags}"
        end

        def text(source) = source.lines.map(&:chomp).join(' ')
      end
    end
  end
end
