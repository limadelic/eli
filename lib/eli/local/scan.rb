module Eli
  module Local
    class Scan
      CHECKS = [
        Checks::Keyed, Checks::Keylen, Checks::Dupkey, Checks::Nodate,
        Checks::Nohuman, Checks::Swear, Checks::Cap, Checks::Linelen,
        Checks::Bullet, Checks::Index, Checks::Plans, Checks::Role,
        Checks::Gig, Checks::Shape
      ].freeze
      FORK = %r{(\A|/)CLAUDE\.local\.[^/]+\.md\z}

      def initialize(text, rules = Rules.new, file: nil, mode: nil)
        @rows = Rows.new(text).to_a
        @rules = rules
        @file = file
        @mode = mode
        @kind = FORK.match?(file.to_s) ? 'fork' : 'core'
      end

      def hits
        found = CHECKS.flat_map { |check| built(check).hits(@rows) }
        ordered = found.each_with_index.sort_by do |hit, at|
          [hit.line, hit.id, at]
        end
        ordered.map(&:first)
      end

      private

      def built(check)
        return Checks::Need.new(@mode) if swapped?(check)

        check.new(@rules, @kind, @file)
      end

      def swapped?(check)
        (check == Checks::Role && @mode == 'role') ||
          (check == Checks::Gig && @mode == 'gig' && @kind == 'core')
      end
    end
  end
end
