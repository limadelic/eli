module Eli
  module Kinds
    class Pr
      class Wip
        def initialize(names, size, rules = Rules.new)
          @names = names
          @size = size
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
          @size.files > @max['files'] ? ["#{@size.files} files"] : []
        end

        def over_lines
          @size.added > @max['lines'] ? ["#{@size.added} lines"] : []
        end
      end
    end
  end
end
