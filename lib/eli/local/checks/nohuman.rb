module Eli
  module Local
    module Checks
      class Nohuman < Check
        ID = 'local/nohuman'.freeze
        HUMAN = word('the human')

        def flag?(row)
          HUMAN.match?(folded(row))
        end

        def message(_row)
          'names the human'
        end
      end
    end
  end
end
