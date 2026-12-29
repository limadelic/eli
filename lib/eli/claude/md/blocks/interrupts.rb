require_relative 'marks'
require_relative 'html'
module Eli
  module Claude
    module Md
      class Blocks
        module Interrupts
          include Marks

          def lazy?(line, prev)
            prev && !BLANK.match?(prev) && !BLANK.match?(line) &&
              !interrupt?(line)
          end

          def continues?(line)
            !BLANK.match?(line) && !UNDERLINE.match?(line) && !interrupt?(line)
          end

          def interrupt?(line)
            [ATX, FENCE, RULE, QUOTE].any? { |re| re.match?(line) } ||
              item?(line) || Html.find(line, true)
          end

          def item?(line)
            item = ITEM.match(line)
            return false unless item
            return !BLANK.match?(item.post_match) if item[2].match?(BULLET)

            ORDERED_ONE.match?(item[2])
          end
        end
      end
    end
  end
end
