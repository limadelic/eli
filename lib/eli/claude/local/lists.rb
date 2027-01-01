require_relative 'rules'
require_relative 'files/texts'

module Eli
  module Claude
    module Local
      module Lists
        include Rules
        Texts = Files::Texts

        SHARED = [
          Keyed, List, Keylen, Linelen,
          Nodate, Nohuman, Swear, Dupkey,
          Cap
        ].freeze
        LISTS = {
          'core' => [
            *SHARED, Shape, Once, Index,
            Role, Gig
          ],
          'fork' => [
            *SHARED, Fork, Refs, Once,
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

        def self.rules(name, texts = Texts.new)
          shown = name == 'fork' ? texts.hiding(Fork.locked) : texts
          LISTS.fetch(name).map { |check| check.rule(shown) }
        end
      end
    end
  end
end
