require_relative '../md/blocks'
require_relative '../../output/finding'

module Eli
  module Claude
    module Global
      class Lists
        Blocks = Md::Blocks
        Finding = Output::Finding
        LOOSE = %i[para code quote html].freeze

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
          return [node.line] if LOOSE.include?(node.kind)
          return [] unless node.kind == :item

          kids(node).filter_map do |kid|
            node.line + kid.line - 1 if LOOSE.include?(kid.kind)
          end
        end

        def kids(node)
          lead = node.children.first&.kind == :para
          lead ? node.children.drop(1) : node.children
        end

        def finding(line, owner)
          text = "#{owner} is a list, this line is not an item"
          Finding.new(line, nil, text)
        end
      end
    end
  end
end
