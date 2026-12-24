module Eli
  class Pr
    class Done
      def initialize(names, diff)
        @names = names
        @diff = diff
      end

      def lines
        return [] unless @names.include?('done')

        over + under
      end

      private

      def over
        [
          cap(@diff.files, Limits::PR_MAX_FILES, 'files'),
          cap(@diff.added, Limits::PR_MAX_LINES, 'lines')
        ].compact
      end

      def cap(size, max, what)
        "pr/size done has #{size} #{what}, max is #{max}" if size > max
      end

      def under
        return [] if @diff.files.zero? || passes

        text = "pr/size done has #{@diff.files} files and #{@diff.added} lines"
        ["#{text}, #{min}"]
      end

      def passes
        @diff.files > Limits::PR_MIN_FILES || @diff.added > Limits::PR_MIN_LINES
      end

      def min
        "min is over #{Limits::PR_MIN_FILES} files " \
          "or over #{Limits::PR_MIN_LINES} lines"
      end
    end
  end
end
