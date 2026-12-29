require_relative 'flank'

module Eli
  module Claude
    module Md
      class Inline
        class Closer
          def initialize(text, scan)
            @text = text
            @scan = scan
            @dead = {}
          end

          def find(mark)
            return if dead?(mark)

            rest = @text[@scan.charpos..]
            at = shut(mark, rest)
            @dead[mark] = @scan.pos unless at
            at && consume(rest, at, mark)
          end

          private

          def dead?(mark)
            @dead.key?(mark) && @dead[mark] <= @scan.pos
          end

          def shut(mark, rest)
            found = rest.enum_for(:scan, pattern(mark)).lazy
              .map { Regexp.last_match }
            found.find { |hit| shut?(mark, rest, hit) }&.begin(0)
          end

          def pattern(mark)
            run = Regexp.escape(mark[0])
            /(?<!#{run})#{Regexp.escape(mark)}(?!#{run})/
          end

          def shut?(mark, rest, hit)
            after = rest[hit.end(0)] || ' '
            Flank.new(mark, rest[hit.begin(0) - 1], after).closer?
          end

          def consume(rest, at, mark)
            @scan.pos += rest[0, at + mark.size].bytesize
            rest[0, at]
          end
        end
      end
    end
  end
end
