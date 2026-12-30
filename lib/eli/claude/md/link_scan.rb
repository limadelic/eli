require_relative 'link'
require_relative 'region'
module Eli
  module Claude
    module Md
      class LinkScan
        HEADING = Region::HEADING
        CODE = /(?<!`)(`+)(?!`)(.*?)(?<!`)\1(?!`)/
        TEXT = /(?:[^\[\]]|\[[^\[\]]*\])*/
        DEST = /<([^<>]*)>|((?:[^()\s]|\([^()\s]*\))+)/
        TITLE = /\s+(?:"[^"]*"|'[^']*')/
        TAIL = /\(#{DEST}(?:#{TITLE})?\s*\)/
        IMAGE = /!\[#{TEXT}\]#{TAIL}/
        INLINE = /\[#{TEXT}\]#{TAIL}/
        REFERENCE = /\A\s{0,3}\[(?!\^)[^\]]+\]:\s*#{DEST}/
        LINK = Regexp.union(INLINE, REFERENCE)

        def initialize(rows)
          @rows = rows
        end

        def links
          name = nil
          @rows.each_with_index.flat_map do |row, index|
            name = heading(row) || name
            targets(row).map { |target| Link.new(index + 1, name, target) }
          end
        end

        private

        def heading(row)
          HEADING.match(row)&.[](1)
        end

        def targets(row)
          row.gsub(CODE, '').gsub(IMAGE, '').scan(LINK).flatten.compact
        end
      end
    end
  end
end
