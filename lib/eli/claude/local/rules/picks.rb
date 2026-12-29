require_relative '.'
require_relative 'need'
require_relative 'plan/picks'

module Eli
  module Claude
    module Local
      module Rules
        class Picks
          PlanPicks = Plan::Picks

          def initialize(texts, kind, file, text, mode)
            @texts = texts
            @kind = kind
            @file = file
            @text = text
            @mode = mode
          end

          def all
            if @kind == 'plan'
              return PlanPicks.new(@texts, @kind, @file, @text).all
            end

            CHECKS.map { |check| built(check) }
          end

          private

          def built(check)
            return Need.new(@mode) if swapped?(check)

            check.new(@texts, @kind, @file)
          end

          def swapped?(check)
            (check == Role && @mode == 'role') ||
              (check == Gig && @mode == 'gig' && @kind == 'core')
          end
        end
      end
    end
  end
end
