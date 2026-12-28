module Eli
  module Local
    def self.row(...) = Row.new(...)

    class Row < Struct.new(
      :line, :text, :shown, :owner, :mark, :size, :top, :whole, :block,
      keyword_init: true
    )
      def heading?
        text.match?(/\A#+( |\z)/)
      end

      def ruled?
        text.match?(/\A-( |\z)/)
      end
    end
  end
end
