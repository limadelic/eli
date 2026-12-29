module Eli
  module Kinds
    module Claude
      module Agent
        class Body
          include Md::Reader
          HEAD = Front::HEAD
          def initialize(text)
            @nodes = Blocks.new(lines(text)).nodes
          end

          def faults(limits)
            Sections.new(self, limits.value('sections')).faults +
              Steps.new(self, limits.value('steps')).faults +
              Chars.new(self, limits.value('step')).faults +
              Mark.new(self, limits.value('bullet')).faults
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
end
