module Eli
  module Local
    def self.order = Order

    module Order
      PUNCT = " _-,;:!?.'\"()[]{}@*/\\&#%`^+<=>|~$".freeze

      def self.key(text)
        return table_key(text) if text.ascii_only?

        groups = letters(text)
        [ranks(groups), marks(groups), uppers(groups)]
      end

      def self.table_key(text)
        cells = text.each_char.map { |char| TABLE[char.ord] }
        [cells.map(&:first), cells.map { [] }, cells.map(&:last)]
      end

      def self.memo
        Hash.new { |cache, text| cache[text] = key(text) }
      end

      def self.letters(text)
        chars = text.unicode_normalize(:nfd).each_char
        chars.slice_when { |_, char| !mark?(char) }.to_a
      end

      def self.ranks(groups)
        groups.map { |group| rank(group.first) }
      end

      def self.marks(groups)
        groups.map { |group| group.drop(1).map(&:ord) }
      end

      def self.uppers(groups)
        groups.map { |group| upper?(group.first) }
      end

      def self.mark?(char)
        char.match?(/\p{Mn}/)
      end

      def self.rank(char)
        return [0, PUNCT.index(char)] if PUNCT.include?(char)
        return [2, char.to_i] if char.match?(/\d/)
        return [3, char.downcase.ord] if char.match?(/[[:alpha:]]/)

        [1, char.ord]
      end

      def self.upper?(char)
        char == char.downcase ? 0 : 1
      end

      TABLE = (0..127).map { |code| [rank(code.chr), upper?(code.chr)] }.freeze
    end
  end
end
