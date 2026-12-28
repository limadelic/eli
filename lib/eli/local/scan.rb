require_relative 'checks/plan/shape'
require_relative 'checks/plan/bullet'
require_relative 'checks/plan/cap'
require_relative 'checks/plan/linelen'
require_relative 'checks/plan/steps'
require_relative 'checks/plan/size'

module Eli
  module Local
    class Scan
      CHECKS = [
        Checks::Row::Keyed, Checks::Row::Keylen, Checks::Row::Dupkey,
        Checks::Nodate, Checks::Nohuman, Checks::Swear, Checks::Cap,
        Checks::Row::Linelen, Checks::Row::Bullet, Checks::Row::Index,
        Checks::Plans, Checks::Role, Checks::Gig, Checks::Shape
      ].freeze
      PLAN = [
        Checks::Plan::Shape, Checks::Plan::Bullet, Checks::Plan::Cap,
        Checks::Plan::Linelen, Checks::Plan::Steps, Checks::Plan::Size
      ].freeze
      FORK = %r{(\A|/)CLAUDE\.local\.[^/]+\.md\z}

      def initialize(text, rules = Rules.new, file: nil, mode: nil, kind: nil)
        @rows, @loose = Rows.new(text).both
        @rules, @text = rules, text
        @file = file
        @mode = mode
        @kind = kind || (FORK.match?(file.to_s) ? 'fork' : 'core')
      end

      def hits
        found = checks.flat_map { |check| built(check).hits(feed(check)) }
        ordered = found.each_with_index.sort_by do |hit, at|
          [hit.line, hit.id, at]
        end
        ordered.map(&:first)
      end

      private

      def checks
        @kind == 'plan' ? PLAN : CHECKS
      end

      def built(check)
        return Checks::Need.new(@mode) if swapped?(check)
        return Checks::Plan::Size.new(@text) if check == Checks::Plan::Size

        check.new(@rules, @kind, @file)
      end

      def feed(check)
        wide = check == Checks::Row::Keyed || swapped?(check)
        wide ? [*@rows, *@loose] : @rows
      end

      def swapped?(check)
        (check == Checks::Role && @mode == 'role') ||
          (check == Checks::Gig && @mode == 'gig' && @kind == 'core')
      end
    end
  end
end
