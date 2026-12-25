module Eli
  module Agent
    class Body
      def initialize(text)
        @nodes = Local::Reader::Blocks.new(lines(text)).nodes
      end

      def faults(limits)
        Sections.new(self, limits.value('sections')).faults
      end

      def headings
        @nodes.select { |node| level2?(node) }
      end

      private

      def lines(text)
        Local::Reader::Text.lines(text).join("\n")
          .sub(Front::HEAD) { |head| "\n" * head.count("\n") }
          .split("\n", -1)
      end

      def level2?(node)
        node.kind == :heading && node.depth == 2
      end
    end
  end
end
