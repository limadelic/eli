require_relative '.'
require_relative 'need'
require_relative 'plan/picks'

module Eli
  module Claude
    module Local
      module Rules
        class Picks
          PlanPicks = Plan::Picks

          def initialize(texts, file, path, text, mode)
            @texts = texts
            @file = file
            @path = path
            @text = text
            @mode = mode
          end

          def all
            if @file == 'plan'
              return PlanPicks.new(@texts, @file, @path, @text).all
            end

            CHECKS.map { |check| built(check) }
          end

          private

          def built(check)
            return Need.new(@mode) if swapped?(check)

            check.new(@texts, @file, @path)
          end

          def swapped?(check)
            (check == Role && @mode == 'role') ||
              (check == Gig && @mode == 'gig' && @file == 'core')
          end
        end
      end
    end
  end
end
