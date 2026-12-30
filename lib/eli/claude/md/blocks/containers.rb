require_relative 'marks'
require_relative '../text'
module Eli
  module Claude
    module Md
      class Blocks
        module Containers
          include Marks

          def quote(at)
            return unless QUOTE.match?(@lines[at])

            stop, body = gather(at, []) { |line, prev| quoted(line, prev) }
            [made(:quote, at, children: Blocks.new(body).nodes), stop]
          end

          def quoted(line, prev)
            return line.sub(QUOTE_MARK, '') if QUOTE.match?(line)

            line if lazy?(line, prev)
          end

          def item(at)
            mark = ITEM.match(@lines[at])
            return unless mark

            stop, body = items(at, mark)
            fields = { mark: mark[2], text: Text.row(@lines[at]) }
            [made(:item, at, children: Blocks.new(body).nodes, **fields), stop]
          end

          def items(at, mark)
            col, first = opening(mark)
            gather(at + 1, [first]) { |line, prev| member(line, prev, col) }
          end

          def opening(mark)
            rest = mark.post_match
            n = rest[/\A[ \t]*/].size
            n = 1 if n > 4 || BLANK.match?(rest)
            [mark[0].size + n, rest[n..] || '']
          end

          def member(line, prev, col)
            line = Text.indent(line)
            return line[col..] if line.start_with?(' ' * col)
            return '' if BLANK.match?(line)
            return if ITEM.match?(line)

            line if lazy?(line, prev)
          end

          def gather(from, body)
            while from < @lines.size && (part = yield(@lines[from], body.last))
              body << part
              from += 1
            end
            [from, body]
          end
        end
      end
    end
  end
end
