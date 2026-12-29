require_relative 'shape'
require_relative 'bullet'
require_relative 'cap'
require_relative 'linelen'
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
              [Shape, Bullet, Cap, Linelen, Steps].map do |check|
                check.new(@texts, @file, @path)
              end
            end
          end
        end
      end
    end
  end
end
