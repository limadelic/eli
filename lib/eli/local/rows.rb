module Eli
  module Local
    class Rows
      def initialize(text)
        @lines = Reader::Text.lines(text)
      end

      def to_a
        @owner = nil
        nodes.filter_map { |node| row(node) }
      end

      private

      def nodes
        Reader::Blocks.new(@lines).nodes
      end

      def row(node)
        return heading(node) if node.kind == :heading

        item(node) if node.kind == :item
      end

      def heading(node)
        @owner = node.label
        Row.new(line: node.line, text: @owner, shown: node.shown)
      end

      def item(node)
        Row.new(
          line: node.line, text: node.text, owner: @owner,
          mark: node.mark, size: Reader::Text.squeeze(node.plain).size
        )
      end
    end
  end
end
