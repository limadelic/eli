module Eli
  module Kinds
    class Pr
      class Diff
        def initialize(text)
          @rows = text.split("\n").map { |row| row.split("\t") }
        end

        def files
          @rows.size
        end

        def added
          @rows.sum { |row| row[0].to_i }
        end
      end
    end
  end
end
