require_relative 'checks'

module Eli
  module Kinds
    module Local
      module Lists
        include Checks

        SHARED = [
          Keyed, Keylen, Linelen,
          Nodate, Nohuman, Swear, Dupkey,
          Cap
        ].freeze
        LISTS = {
          'core' => [
            *SHARED, Shape, Once, Index,
            Role, Gig
          ],
          'fork' => [
            *SHARED, Fork, Plans, Once,
            Role, Gig
          ],
          'local' => [
            *SHARED, Shape, Fork, Once,
            Index, Role, Gig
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
end
