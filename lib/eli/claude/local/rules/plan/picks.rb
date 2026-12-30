require_relative 'shape'
require_relative 'mark'
require_relative 'bullets'
require_relative 'width'
require_relative 'steps'
require_relative 'size'

module Eli
  module Claude
    module Local
      module Rules
        module Plan
          class Picks
            def initialize(texts, file, path, text)
              @texts = texts
              @file = file
              @path = path
              @text = text
            end

            def all
              [*built, Size.new(@text)]
            end

            private

            def built
              [Shape, Mark, Bullets, Width, Steps].map do |check|
                check.new(@texts, @file, @path)
              end
            end
          end
        end
      end
    end
  end
end
