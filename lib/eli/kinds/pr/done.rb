module Eli
  module Kinds
    class Pr
      class Done
        def initialize(names, size, rules = Rules.new)
          @names = names
          @size = size
          @rules = rules
        end

        def lines
          return [] unless @names.include?('done')

          over + under
        end

        private

        def over
          [
            cap(@size.files, @rules.max['files'], 'files'),
            cap(@size.added, @rules.max['lines'], 'lines')
          ].compact
        end

        def cap(size, max, what)
          "pr/size done has #{size} #{what}, max is #{max}" if size > max
        end

        def under
          return [] if @size.files.zero? || passes

          text = "pr/size done has #{@size.files} files " \
            "and #{@size.added} lines"
          ["#{text}, #{min}"]
        end

        def passes
          @size.files > @rules.min['files'] || @size.added > @rules.min['lines']
        end

        def min
          "min is over #{@rules.min['files']} files " \
            "or over #{@rules.min['lines']} lines"
        end
      end
    end
  end
end
