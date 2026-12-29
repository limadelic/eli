require_relative 'shape'
require_relative 'bullet'
require_relative 'cap'
require_relative 'linelen'
require_relative 'steps'
require_relative 'size'

module Eli
  module Kinds
    module Local
      module Checks
        module Plan
          class Picks
            def initialize(rules, kind, file, text)
              @rules = rules
              @kind = kind
              @file = file
              @text = text
            end

            def all
              [*built, Size.new(@text)]
            end

            private

            def built
              [Shape, Bullet, Cap, Linelen, Steps].map do |check|
                check.new(@rules, @kind, @file)
              end
            end
          end
        end
      end
    end
  end
end
