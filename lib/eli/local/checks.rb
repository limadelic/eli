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
      CHECKS = [
        Row.keyed, Row.keylen, Row.dupkey, Nodate, Nohuman, Swear, Cap,
        Row.linelen, Row.bullet, Row.index, Plans, Role, Gig, Shape
      ].freeze
    end
  end
end
