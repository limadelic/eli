require_relative 'checks/check'
require_relative 'checks/row/bullet'
require_relative 'checks/row/dupkey'
require_relative 'checks/row/index'
require_relative 'checks/row/keyed'
require_relative 'checks/row/keylen'
require_relative 'checks/row/linelen'
require_relative 'checks/nodate'
require_relative 'checks/nohuman'
require_relative 'checks/swear'
require_relative 'checks/cap'
require_relative 'checks/shape'
require_relative 'checks/once'
require_relative 'checks/role'
require_relative 'checks/gig'
require_relative 'checks/fork'
require_relative 'checks/plan/plans'

module Eli
  module Kinds
    module Local
      module Checks
        Plans = Plan::Plans
        include Row

        CHECKS = [
          Keyed, Keylen, Dupkey, Nodate, Nohuman, Swear, Cap,
          Linelen, Bullet, Index, Plans, Role, Gig, Shape
        ].freeze
      end
    end
  end
end
