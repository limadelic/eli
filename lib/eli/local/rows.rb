module Eli
  module Local
    class Rows
      def initialize(text)
        @lines = Reader::Text.lines(text)
      end

      def to_a
        @owner = nil
        @top = top
        nodes.filter_map { |node| row(node) }
      end

      private

      def top
        @lines.index { |line| !Reader::Text.trim(line).empty? }.to_i + 1
      end

      def nodes
        Reader::Blocks.new(@lines).nodes
      end

      def row(node)
        return heading(node) if node.kind == :heading

        item(node) if node.kind == :item
      end

      def heading(node)
        @owner = node.label
        Row.new(
          line: node.line, text: @owner, shown: node.shown,
          top: node.line == @top
        )
      end

      def item(node)
        plain = Reader::Text.squeeze(node.plain)
        Row.new(
          line: node.line, text: node.text, owner: @owner,
          mark: node.mark, whole: "#{node.mark} #{plain}", size: plain.size
        )
      end
    end
  end
end
