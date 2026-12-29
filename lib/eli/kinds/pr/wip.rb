module Eli
  module Kinds
    class Pr
      class Wip
        def initialize(names, diff, rules = Rules.new)
          @names = names
          @diff = diff
          @max = rules.max
        end

        def lines
          return [] if @names.include?('done') || !@names.include?('wip')

          cuts.map { |cut| "pr/size wip has #{cut} and no done" }
        end

        private

        def cuts
          over_files + over_lines
        end

        def over_files
          @diff.files > @max['files'] ? ["#{@diff.files} files"] : []
        end

        def over_lines
          @diff.added > @max['lines'] ? ["#{@diff.added} lines"] : []
        end
      end
    end
  end
end
