module Eli
  module Claude
    module Md
      module Reader
        class Flank
          SPACE = /[[:space:]]/
          PUNCT = /[\p{P}\p{S}]/

          def initialize(mark, before, after)
            @mark = mark
            @before = before
            @after = after
          end

          def opener?
            left && (star? || !right || PUNCT.match?(@before))
          end

          def closer?
            right && (star? || !left || PUNCT.match?(@after))
          end

          private

          def left
            !SPACE.match?(@after) && (!PUNCT.match?(@after) || edge?(@before))
          end

          def right
            !SPACE.match?(@before) && (!PUNCT.match?(@before) || edge?(@after))
          end

          def edge?(char)
            SPACE.match?(char) || PUNCT.match?(char)
          end

          def star?
            @mark.start_with?('*')
          end
        end
      end
    end
  end
end
