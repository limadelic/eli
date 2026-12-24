module Eli
  class Pr
    class Wip
      def initialize(names, diff)
        @names = names
        @diff = diff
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
        @diff.files > Limits::PR_MAX_FILES ? ["#{@diff.files} files"] : []
      end

      def over_lines
        @diff.added > Limits::PR_MAX_LINES ? ["#{@diff.added} lines"] : []
      end
    end
  end
end
