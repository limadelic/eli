module Eli
  module Local
    class Scan
      CHECKS = [
        Checks::Keyed, Checks::Keylen, Checks::Dupkey, Checks::Nodate,
        Checks::Nohuman, Checks::Swear, Checks::Cap, Checks::Linelen,
        Checks::Bullet
      ].freeze

      def initialize(text, rules = Rules.new)
        @rows = Rows.new(text).to_a
        @rules = rules
      end

      def hits
        found = CHECKS.flat_map { |check| check.new(@rules).hits(@rows) }
        found.sort_by { |hit| [hit.line, hit.id] }
      end
    end
  end
end
