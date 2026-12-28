require_relative 'outline'

module Eli
  module Local
    module Checks
      module Plan
        class Steps < Check
          ID = 'plan/steps'.freeze

          def id = ID
          BOX = /\A- \[[ x]\] \S/

          def initialize(_rules, kind = nil, file = nil)
            super(Outline.new('plan'), kind, file)
          end

          def flag?(row)
            @rules.boxed.include?(row.owner) && !BOX.match?(row.text)
          end

          def message(_row)
            'a step is a checkbox, use "- [ ] "'
          end
        end
      end
    end
  end
end
