module Eli
  module Local
    module Checks
      class Nohuman < Check
        ID = 'local/nohuman'.freeze
        RULE = '- A ruling does not say "the human".'
        HUMAN = word('the human')

        def self.rule(_rules = nil) = RULE

        def id = ID

        def flag?(row)
          HUMAN.match?(Key.body(folded(row)))
        end

        def message(_row)
          'names the human, cut the name'
        end
      end
    end
  end
end
