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
          moves.sort_by(&:last).map { |old, new| text(old, new) }
        end

        private

        def moves
          deleted = paths('D')
          added = paths('A')
          return [] if deleted.empty? || added.empty?

          pick(ranked(deleted, added))
        end

        def ranked(deleted, added)
          old = contents(deleted, @git.base(@base, @tip))
          new = contents(added, @tip)
          found = old.product(new).filter_map { |a, b| candidate(a, b) }
          found.sort_by { |score, from, to| [-score, to, from] }
        end

        def candidate(old, new)
          pair = Pair.new(Body.new(old.last), Body.new(new.last), @limit)
          [pair.score, old.first, new.first] if pair.move?
        end

        def pick(ranked)
          ranked.each_with_object([]) do |(_score, old, new), pairs|
            used = pairs.flatten
            pairs << [old, new] if (used & [old, new]).empty?
          end
        end

        def contents(names, rev)
          names.map { |name| [name, @git.show(rev, name)] }
        end

        def paths(kind)
          status.select { |row| row.first == kind }.map(&:last)
        end

        def status
          @status ||= @git.status(@base, @tip, @limit)
        end

        def text(old, new)
          "#{new} is a move of #{old} that git does not pair: " \
            'commit the git mv alone, before you edit the file'
        end
      end
    end
  end
end
