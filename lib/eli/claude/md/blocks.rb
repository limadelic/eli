require_relative 'blocks/interrupts'
require_relative 'blocks/containers'
require_relative 'blocks/marks'
require_relative 'blocks/block'
require_relative 'blocks/html'
require_relative 'text'
module Eli
  module Claude
    module Md
      class Blocks
        include Marks
        include Interrupts
        include Containers

        TAKERS = %i[
          blank fenced indented html atx quote rule item paragraph
        ].freeze

        def initialize(lines)
          @lines = lines
        end

        def nodes
          parts = []
          at = 0
          at = step(parts, at) while at < @lines.size
          parts
        end

        private

        def step(parts, at)
          node, stop = take(at)
          parts << node if node
          stop
        end

        def take(at)
          TAKERS.lazy.filter_map { |name| send(name, at) }.first
        end

        def made(kind, at, **fields)
          Block.new(kind:, line: at + 1, **fields)
        end

        def body(from, to)
          @lines[from...to].join("\n")
        end

        def blank(at)
          [nil, at + 1] if BLANK.match?(@lines[at])
        end

        def fenced(at)
          return unless FENCE.match?(@lines[at])

          run = FENCE.match(@lines[at])[1]
          stop = closing(at + 1, run)
          [made(:code, at, text: body(at + 1, stop)), stop + 1]
        end

        def closing(at, run)
          at += 1 while at < @lines.size && !Marks.closes?(@lines[at], run)
          at
        end

        def indented(at)
          return unless INDENT.match?(@lines[at])

          stop = through(at) do |line|
            INDENT.match?(line) || BLANK.match?(line)
          end
          [made(:code, at, text: body(at, stop)), stop]
        end

        def html(at)
          pair = Html.find(@lines[at])
          return unless pair

          stop = through(at) { |line| !pair[1].match?(line) } + 1
          [made(:html, at, text: body(at, stop)), stop]
        end

        def atx(at)
          mark = ATX.match(@lines[at])
          return unless mark

          text = Text.trim(mark[2].sub(CLOSING, ''))
          fields = { depth: mark[1].size, text:, shown: Text.shown(@lines[at]) }
          [made(:heading, at, **fields), at + 1]
        end

        def rule(at)
          [made(:rule, at), at + 1] if RULE.match?(@lines[at])
        end

        def paragraph(at)
          stop = through(at + 1) { |line| continues?(line) }
          return setext(at, stop) if UNDERLINE.match?(@lines[stop].to_s)

          [made(:para, at, text: Text.join(@lines[at...stop])), stop]
        end

        def setext(at, stop)
          depth = @lines[stop].include?('=') ? 1 : 2
          text = Text.join(@lines[at...stop])
          fields = { depth:, text:, shown: Text.shown(@lines[at]) }
          [made(:heading, at, **fields), stop + 1]
        end

        def through(at)
          at += 1 while at < @lines.size && yield(@lines[at])
          at
        end
      end
    end
  end
end
