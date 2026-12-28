module Eli
  module Local
    module Checks
      def self.list(...) = Lists.list(...)

      module Lists
        SHARED = [
          Row.keyed, Row.keylen, Row.linelen,
          Nodate, Nohuman, Swear, Row.dupkey,
          Cap
        ].freeze
        LISTS = {
          'core' => [
            *SHARED, Shape, Once, Row.index,
            Role, Gig
          ],
          'fork' => [
            *SHARED, Fork, Plans, Once,
            Role, Gig
          ],
          'local' => [
            *SHARED, Shape, Fork, Once,
            Row.index, Role, Gig
          ]
        }.freeze

        def self.list(name) = LISTS[name]
      end
    end
  end
end
