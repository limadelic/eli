require_relative '../row/bullet'
require_relative 'outline'

module Eli
  module Local
    module Checks
      module Plan
        class Bullet < Checks::Row::Bullet
          ID = 'plan/bullets'.freeze

          def initialize(_rules, kind = nil, file = nil)
            super(Outline.new('plan'), kind, file)
          end

          private

          def hit(row, text)
            super(row, "bullet #{text}")
          end
        end
      end
    end
  end
end
