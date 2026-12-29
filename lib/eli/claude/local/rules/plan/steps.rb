require_relative '../check'
require_relative 'outline'

module Eli
  module Claude
    module Local
      module Rules
        module Plan
          class Steps < Check
            ID = 'plan/steps'.freeze

            BOX = /\A- \[[ x]\] \S/

            def initialize(_texts, kind = nil, file = nil)
              super(Outline.new('plan'), kind, file)
            end

            def flag?(row)
              @template.boxed.include?(row.owner) && !BOX.match?(row.text)
            end

            def message(_row)
              'a step is a checkbox, use "- [ ] "'
            end
          end
        end
      end
    end
  end
end
