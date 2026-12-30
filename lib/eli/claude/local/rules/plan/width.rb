require_relative '../row/linelen'
require_relative 'outline'

module Eli
  module Claude
    module Local
      module Rules
        module Plan
          include Row

          class Width < Linelen
            ID = 'plan/bullets'.freeze

            def initialize(_texts, file = nil, path = nil)
              super(Outline.new, file, path)
            end
          end
        end
      end
    end
  end
end
