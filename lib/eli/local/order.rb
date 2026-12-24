module Eli
  module Local
    module Order
      PUNCT = " _-,;:!?.'\"()[]{}@*/\\&#%`^+<=>|~$".freeze

      def self.key(text)
        chars = text.each_char.to_a
        [chars.map { |char| rank(char) }, chars.map { |char| upper?(char) }]
      end

      def self.rank(char)
        return PUNCT.index(char) if PUNCT.include?(char)
        return 100 + char.to_i if char.match?(/\d/)
        return 200 + char.downcase.ord if char.match?(/[[:alpha:]]/)

        300 + char.ord
      end

      def self.upper?(char)
        char == char.downcase ? 0 : 1
      end
    end
  end
end
