module Eli
  module Kinds
    module Claude
      class Scan
        Blocks = Eli::Claude::Md::Blocks
        Text = Eli::Claude::Md::Blocks::Text
        Inline = Eli::Claude::Md::Blocks::Inline
        ESCAPE = Inline::ESCAPE
        Link = Eli::Claude::Md::Link
        TITLE = Eli::Claude::Md::Blocks::Targets::TITLE
        LABEL = /\A {0,3}\[(?!\^)[^\]\n]+\]:\s*/
        TAIL = /(<[^<>\n]*>|\S+)(?:#{TITLE})?[ \t]*(?:\n|\z)/
        DEFINITION = /#{LABEL}#{TAIL}/
        NESTS = %i[item quote].freeze

        attr_reader :folder

        def initialize(text, folder)
          @nodes = Blocks.new(Text.lines(text)).nodes
          @folder = folder
        end

        def items
          @nodes.select { |node| node.kind == :item }
        end

        def links
          walk(@nodes, 0)
        end

        private

        def walk(nodes, base)
          nodes.flat_map { |node| found(node, base) }
        end

        def found(node, base)
          line = base + node.line
          return walk(node.children, line - 1) if NESTS.include?(node.kind)
          return definitions(node.text, line) if node.kind == :para

          node.kind == :heading ? inline(node.text, line) : []
        end

        def definitions(text, line)
          match = DEFINITION.match(text)
          return inline(text, line) unless match

          found = link(line, match[1])
          [found, *definitions(match.post_match, line + match[0].count("\n"))]
        end

        def inline(text, line)
          Inline.targets(text).map do |dest, start|
            link(line + text[0, start].count("\n"), dest)
          end
        end

        def link(line, raw)
          Link.new(line, nil, destination(raw))
        end

        def destination(raw)
          path = raw.start_with?('<') ? raw[1...-1] : raw
          path.gsub(ESCAPE, '\1')
        end
      end
    end
  end
end
