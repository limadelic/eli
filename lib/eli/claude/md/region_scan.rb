require_relative 'region'
require_relative 'bullet'
module Eli
  module Claude
    module Md
      class RegionScan
        HEADING = Region::HEADING
        BULLET = /\A(\s*)([-*+])\s+(.*?)\s*\z/
        RULE = /\A\s*([-*_])(\s*\1){2,}\s*\z/
        TABLE = /\A\s*\|/
        NUMBERED = /\A\s*1[.)]\s/

        def initialize(rows)
          @rows = rows
        end

        def regions
          found = []
          @rows.each_with_index.inject(nil) do |open, (row, index)|
            take(found, open, row, index + 1)
          end
          found
        end

        private

        def take(regions, open, row, number)
          return start(regions, row, number) if HEADING.match?(row)
          return nil if breaks?(row)
          return add(regions, row, number) if BULLET.match?(row)

          continue(open, row.strip)
        end

        def breaks?(row)
          RULE.match?(row) || TABLE.match?(row) || NUMBERED.match?(row)
        end

        def start(regions, row, number)
          regions << Region.new(HEADING.match(row)[1], number)
          nil
        end

        def add(regions, row, number)
          indent, mark, text = BULLET.match(row).captures
          bullet = Bullet.new(number, mark, indent.size, text)
          current(regions).bullets << bullet
          bullet
        end

        def current(regions)
          regions << Region.new(nil) if regions.empty?
          regions.last
        end

        def continue(open, text)
          return nil if text.empty?

          open&.add(text)
          open
        end
      end
    end
  end
end
