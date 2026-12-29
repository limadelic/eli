require_relative '../cap'
require_relative 'outline'

module Eli
  module Claude
    module Local
      module Rules
        module Plan
          class Cap < Rules::Cap
            ID = 'plan/bullets'.freeze

            def initialize(_texts, kind = nil, file = nil)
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
