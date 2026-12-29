require_relative '../row/linelen'
require_relative 'outline'

module Eli
  module Kinds
    module Local
      module Checks
        module Plan
          class Linelen < Row::Linelen
            ID = 'plan/bullets'.freeze

            def initialize(_rules, kind = nil, file = nil)
              super(Outline.new('plan'), kind, file)
            end
          end
        end
      end
    end
  end
end
