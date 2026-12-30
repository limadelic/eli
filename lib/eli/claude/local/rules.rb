require_relative 'rules/check'
require_relative 'rules/row/bullet'
require_relative 'rules/row/dupkey'
require_relative 'rules/row/index'
require_relative 'rules/row/keyed'
require_relative 'rules/row/list'
require_relative 'rules/row/keylen'
require_relative 'rules/row/linelen'
require_relative 'rules/nodate'
require_relative 'rules/nohuman'
require_relative 'rules/swear'
require_relative 'rules/cap'
require_relative 'rules/shape'
require_relative 'rules/once'
require_relative 'rules/role'
require_relative 'rules/gig'
require_relative 'rules/fork'
require_relative 'rules/plan/refs'

module Eli
  module Claude
    module Local
      module Rules
        Refs = Plan::Refs
        include Row

        CHECKS = [
          Keyed, List, Keylen, Dupkey, Nodate, Nohuman, Swear, Cap,
          Linelen, Bullet, Index, Refs, Role, Gig, Shape
        ].freeze
      end
    end
  end
end
