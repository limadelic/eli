require_relative '../row/linelen'
require_relative 'outline'

module Eli
  module Claude
    module Local
      module Rules
        module Plan
          class Linelen < Row::Linelen
            ID = 'plan/bullets'.freeze

            def initialize(_texts, kind = nil, file = nil)
              super(Outline.new('plan'), kind, file)
            end
          end
        end
      end
    end
  end
end
