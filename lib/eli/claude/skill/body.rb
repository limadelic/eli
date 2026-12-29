require_relative 'front'
require_relative '../md/document'
require_relative '../md/blocks'
require_relative 'sections'
require_relative 'steps'
require_relative 'chars'
require_relative 'mark'
require_relative '../md/text'
module Eli
  module Claude
    module Skill
      class Body
        include Eli::Claude::Md
        HEAD = Front::HEAD
        def initialize(text)
          @nodes = Blocks.new(lines(text)).nodes
        end

        def findings(limits)
          Sections.new(self, limits.value('sections')).findings +
            Steps.new(self, limits.value('steps')).findings +
            Chars.new(self, limits.value('step')).findings +
            Mark.new(self, limits.value('bullet')).findings
        end

        def headings
          @nodes.select { |node| level2?(node) }
        end

        def groups
          sections.map { |part| part.drop(1) }
        end

        def steps
          groups.flatten
        end

        private

        def sections
          @nodes.slice_before { |node| level2?(node) }
            .select { |part| level2?(part.first) }
        end

        def lines(text)
          Text.lines(text).join("\n")
            .sub(HEAD) { |head| "\n" * head.count("\n") }
            .split("\n", -1)
        end

        def level2?(node)
          node.kind == :heading && node.depth == 2
        end
      end
    end
  end
end
