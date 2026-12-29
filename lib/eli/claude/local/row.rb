module Eli
  module Claude
    module Local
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
end
