require_relative 'plan/picks'

module Eli
  module Local
    module Checks
      def self.picks(...) = Picks.new(...)

      class Picks
        CHECKS = [
          Row.keyed, Row.keylen, Row.dupkey, Nodate, Nohuman, Swear, Cap,
          Row.linelen, Row.bullet, Row.index, Plans, Role, Gig, Shape
        ].freeze

        def initialize(rules, kind, file, text, mode)
          @rules = rules
          @kind = kind
          @file = file
          @text = text
          @mode = mode
        end

        def all
          return Plan.picks(@rules, @kind, @file, @text).all if @kind == 'plan'

          CHECKS.map { |check| built(check) }
        end

        private

        def built(check)
          return Need.new(@mode) if swapped?(check)

          check.new(@rules, @kind, @file)
        end

        def swapped?(check)
          (check == Role && @mode == 'role') ||
            (check == Gig && @mode == 'gig' && @kind == 'core')
        end
      end
    end
  end
end
