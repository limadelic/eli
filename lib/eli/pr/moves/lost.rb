require_relative 'body'
require_relative 'pair'

module Eli
  module Pr
    module Moves
      class Lost
        def initialize(git, base, tip, limit)
          @git = git
          @base = base
          @tip = tip
          @limit = limit
        end

        def lines
          moves.sort_by(&:last).map { |score, old, new| text(score, old, new) }
        end

        private

        def moves
          deleted = paths('D')
          added = paths('A')
          return [] if deleted.empty? || added.empty?

          pick(ranked(deleted, added))
        end

        def ranked(deleted, added)
          old = bodies(deleted, @git.base(@base, @tip))
          new = bodies(added, @tip)
          found = old.product(new).filter_map { |a, b| candidate(a, b) }
          found.sort_by { |score, from, to| [-score, to, from] }
        end

        def candidate(old, new)
          pair = Pair.new(old.last, new.last, @limit)
          [pair.score, old.first, new.first] if pair.move?
        end

        def pick(ranked)
          ranked.each_with_object([]) do |(score, old, new), pairs|
            used = pairs.flat_map { |_, a, b| [a, b] }
            pairs << [score, old, new] if (used & [old, new]).empty?
          end
        end

        def bodies(names, rev)
          names.map { |name| [name, Body.new(@git.show(rev, name))] }
        end

        def paths(kind)
          status.select { |row| row.first == kind }.map(&:last)
        end

        def status
          @status ||= @git.status(@base, @tip, @limit)
        end

        def text(score, old, new)
          "#{new} is #{old} moved, #{score.floor}% the same, " \
            'but git shows it as new: put the move and the edit in ' \
            'different PRs'
        end
      end
    end
  end
end
