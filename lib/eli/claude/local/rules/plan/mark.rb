require_relative '../row/bullet'
require_relative 'outline'

module Eli
  module Claude
    module Local
      module Rules
        module Plan
          include Row

          class Mark < Bullet
            ID = 'plan/bullets'.freeze

            def initialize(_texts, file = nil, path = nil)
              super(Outline.new, file, path)
            end

            private

            def offense(row, text)
              super(row, "bullet #{text}")
            end
          end
        end
      end
    end
  end
end
