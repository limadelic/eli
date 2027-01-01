require 'prism'

module Eli
  module Cukes
    module Dsl
      class Scan
        Call = Prism::CallNode
        Regex = Prism::RegularExpressionNode
        Self = Prism::SelfNode
        Str = Prism::StringNode
        Definition = Struct.new(:file, :line, :pattern)
        STEPS = %i[Given When Then And But].freeze
        PLAIN = [Regex, Str].freeze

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
          node.is_a?(Call) && bare?(node.receiver) &&
            STEPS.include?(node.name) && node.arguments && bound?(node)
        end

        def bound?(node) = node.block || node.arguments.arguments.size > 1

        def bare?(receiver) = receiver.nil? || receiver.is_a?(Self)

        def definition(node)
          arg = node.arguments.arguments.first
          Definition.new(@file, node.location.start_line, pattern(arg))
        end

        def pattern(arg)
          text = PLAIN.include?(arg.class) ? arg.content_loc.slice : arg.slice
          text.lines.map(&:chomp).join(' ')
        end
      end
    end
  end
end
