module Eli
  module Kinds
    class Pr
      class Done
        def initialize(names, diff, rules = Rules.new)
          @names = names
          @diff = diff
          @rules = rules
        end

        def lines
          return [] unless @names.include?('done')

          over + under
        end

        private

        def over
          [
            cap(@diff.files, @rules.max['files'], 'files'),
            cap(@diff.added, @rules.max['lines'], 'lines')
          ].compact
        end

        def cap(size, max, what)
          "pr/size done has #{size} #{what}, max is #{max}" if size > max
        end

        def under
          return [] if @diff.files.zero? || passes

          text = "pr/size done has #{@diff.files} files " \
            "and #{@diff.added} lines"
          ["#{text}, #{min}"]
        end

        def passes
          @diff.files > @rules.min['files'] || @diff.added > @rules.min['lines']
        end

        def min
          "min is over #{@rules.min['files']} files " \
            "or over #{@rules.min['lines']} lines"
        end
      end
    end
  end
end
