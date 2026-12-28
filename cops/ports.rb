require_relative 'ports/commands'
require_relative 'ports/disk'
require_relative 'ports/terminal'
require_relative 'ports/clock'
require_relative 'ports/env'
require_relative 'ports/home'
require_relative 'ports/processes'
require_relative 'ports/network'
require_relative 'ports/random'

module RuboCop
  module Cop
    module Eli
      module Ports
        TAKEN = %w[Kernel Process].freeze

        TABLE = {
          'commands' => Commands::ROW,
          'disk' => Disk::ROW,
          'terminal' => Terminal::ROW,
          'clock' => Clock::ROW,
          'env' => Env::ROW,
          'home' => Home::ROW,
          'processes' => Processes::ROW,
          'network' => Network::ROW,
          'random' => Random::ROW
        }.freeze
      end
    end
  end
end
