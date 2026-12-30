require_relative '../md/text'
require_relative '../md/blocks'
require_relative 'row'
module Eli
  module Claude
    module Local
      class Rows
        include Md
        LOOSE = %i[para code quote html].freeze

        def initialize(text)
          @lines = Text.lines(text)
        end

        def to_a
          @owner = nil
          @top = top
          nodes.filter_map { |node| row(node) }
        end

        def both
          [to_a, blocks]
        end

        def blocks
          @owner = nil
          nodes.flat_map do |node|
            @owner = node.label if node.kind == :heading
            loose(node)
          end
        end

        private

        def top
          @lines.index { |line| !Text.trim(line).empty? }.to_i + 1
        end

        def nodes
          @nodes ||= Blocks.new(@lines).nodes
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
          plain = Text.squeeze(parts(node).first)
          Row.new(
            line: node.line, text: node.text, owner: @owner,
            mark: node.mark, whole: "#{node.mark} #{plain}", size: plain.size
          )
        end

        def loose(node)
          return [block(node.line, false)] if LOOSE.include?(node.kind)
          return [] unless node.kind == :item

          first = parts(node).last.first
          return [] unless first

          [block(node.line + first.line - 1, first.kind == :item)]
        end

        def parts(node)
          kids = node.children
          return [kids.first.plain, kids.drop(1)] if kids.first&.kind == :para

          ['', kids]
        end

        def block(line, item)
          Row.new(line:, text: '', owner: @owner, block: true, item:)
        end
      end
    end
  end
end
