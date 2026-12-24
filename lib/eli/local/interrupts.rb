module Eli
  module Local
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
          item_interrupt?(line) || Html.find(line, true)
      end

      def item_interrupt?(line)
        item = ITEM.match(line)
        return false unless item
        return !BLANK.match?(item.post_match) if item[2].match?(BULLET)

        ORDERED_ONE.match?(item[2])
      end
    end
  end
end
