require_relative '../cap'
require_relative 'outline'

module Eli
  module Kinds
    module Local
      module Checks
        module Plan
          class Cap < Checks::Cap
            ID = 'plan/bullets'.freeze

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
end
