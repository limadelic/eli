module Eli
  module Pr
    module Moves
      class Pair
        def initialize(old, new, limit)
          @old = old
          @new = new
          @limit = limit
        end

        def move?
          bound >= @limit && score >= @limit
        end

        def score
          @score ||= percent(lcs)
        end

        private

        def bound
          percent(shared)
        end

        def percent(count)
          return 0.0 if larger.zero?

          count * 100.0 / larger
        end

        def larger
          [@old.lines.size, @new.lines.size].max
        end

        def shared
          news = @new.lines.tally
          olds = @old.lines.tally
          olds.sum { |line, count| [count, news.fetch(line, 0)].min }
        end

        def lcs
          start = Array.new(@new.lines.size + 1, 0)
          @old.lines.reduce(start) { |row, line| advance(row, line) }.last
        end

        def advance(row, line)
          fresh = [0]
          @new.lines.each_with_index do |other, j|
            fresh << (line == other ? row[j] + 1 : [row[j + 1], fresh[j]].max)
          end
          fresh
        end
      end
    end
  end
end
