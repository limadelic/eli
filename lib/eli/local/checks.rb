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
require_relative 'checks/plans'

module Eli
  module Local
    module Checks
      include Row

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
      CHECKS = [
        Keyed, Keylen, Dupkey, Nodate, Nohuman, Swear, Cap,
        Linelen, Bullet, Index, Plans, Role, Gig, Shape
      ].freeze
    end
  end
end
