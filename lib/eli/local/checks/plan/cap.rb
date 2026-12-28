require_relative '../cap'
require_relative 'outline'

module Eli
  module Local
    module Checks
      module Plan
        class Cap < Checks.cap
          ID = 'plan/bullets'.freeze

          def id = ID

          def initialize(_rules, kind = nil, file = nil)
            super(Outline.new('plan'), kind, file)
          end

          private

          def word(_owner)
            'bullets'
          end
        end
      end
    end
  end
end
