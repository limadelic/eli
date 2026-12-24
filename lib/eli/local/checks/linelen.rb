module Eli
  module Local
    module Checks
      class Linelen < Check
        ID = 'local/linelen'.freeze

        def flag?(row)
          limit = @rules.bulleted[row.owner]
          limit ? row.size > limit['chars'] : false
        end

        def message(row)
          "over #{@rules.bulleted[row.owner]['chars']} characters"
        end
      end
    end
  end
end
