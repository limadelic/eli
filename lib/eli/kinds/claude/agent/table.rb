require_relative '../../../claude/md/inline'
module Eli
  module Kinds
    module Claude
      module Agent
        class Table
          Inline = Eli::Claude::Md::Inline
          DELIM = /\A\s*\|?\s*:?-+:?\s*(\|\s*:?-+:?\s*)*\|?\s*\z/
          PIPE = /(?<!\\)\|/
          END_PIPE = /(?<!\\)\|\s*\z/

          def self.plain(block)
            return cells(block.text).join(' ') if table?(block)

            [block.own, *Array(block.children).map { |kid| plain(kid) }]
              .join(' ')
          end

          def self.table?(block)
            block.kind == :para && DELIM.match?(block.text.split("\n")[1].to_s)
          end

          def self.cells(text)
            rows = text.split("\n")
            [rows[0], *rows[2..]].flat_map { |row| cut(row) }
              .map { |cell| Inline.plain(cell.strip) }
          end

          def self.cut(row)
            row.sub(/\A\s*\|/, '').sub(END_PIPE, '').split(PIPE)
          end
        end
      end
    end
  end
end
