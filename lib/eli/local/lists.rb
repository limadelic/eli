module Eli
  module Local
    module Lists
      SHARED = [
        Checks::Row::Keyed, Checks::Row::Keylen, Checks::Row::Linelen,
        Checks::Nodate, Checks::Nohuman, Checks::Swear, Checks::Row::Dupkey,
        Checks::Cap
      ].freeze
      LISTS = {
        'core' => [
          *SHARED, Checks::Shape, Checks::Once, Checks::Row::Index,
          Checks::Role, Checks::Gig
        ],
        'fork' => [
          *SHARED, Checks::Fork, Checks::Plans, Checks::Once,
          Checks::Role, Checks::Gig
        ],
        'local' => [
          *SHARED, Checks::Shape, Checks::Fork, Checks::Once,
          Checks::Row::Index, Checks::Role, Checks::Gig
        ]
      }.freeze

      def self.known?(name)
        LISTS.key?(name)
      end

      def self.rules(name, rules = Rules.new)
        LISTS.fetch(name).map { |check| check.rule(rules) }
      end
    end
  end
end
