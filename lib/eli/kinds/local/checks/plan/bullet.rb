require_relative '../row/bullet'
require_relative 'outline'

module Eli
  module Kinds
    module Local
      module Checks
        module Plan
          class Bullet < Row::Bullet
            ID = 'plan/bullets'.freeze

            def initialize(_rules, kind = nil, file = nil)
              super(Outline.new('plan'), kind, file)
            end

            private

            def finding(row, text)
              super(row, "bullet #{text}")
            end
          end
        end
      end
    end
  end
end
