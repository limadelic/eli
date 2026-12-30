require_relative '../md/blocks'
require_relative '../md/loose'
require_relative '../../output/finding'

module Eli
  module Claude
    module Global
      class Lists
        Blocks = Md::Blocks
        Loose = Md::Loose
        KINDS = Loose::KINDS
        Finding = Output::Finding

        def initialize(lines, template)
          @lines = lines
          @template = template
        end

        def findings
          owner = nil
          nodes.flat_map do |node|
            owner = node.text if node.kind == :heading
            owned(node, owner)
          end
        end

        private

        def nodes
          Blocks.new(@lines).nodes
        end

        def owned(node, owner)
          return [] unless @template.own?(owner, 'bullets')

          blocks(node).map { |line| finding(line, owner) }
        end

        def blocks(node)
          return [node.line] if KINDS.include?(node.kind)
          return [] unless node.kind == :item

          found = Loose.new(node)
          found.kids.map { |kid| found.line(kid) }
        end

        def finding(line, owner)
          text = "#{owner} is a list, this line is not an item"
          Finding.new(line, nil, text)
        end
      end
    end
  end
end
