require_relative 'ports/commands'
require_relative 'ports/disk'
require_relative 'ports/terminal'
require_relative 'ports/clock'
require_relative 'ports/env'
require_relative 'ports/home'
require_relative 'ports/processes'

module RuboCop
  module Cop
    module Eli
      module Ports
        TAKEN = %w[Kernel Process].freeze

        TABLE = {
          'commands' => Commands.row,
          'disk' => Disk.row,
          'terminal' => Terminal.row,
          'clock' => Clock.row,
          'env' => Env.row,
          'home' => Home.row,
          'processes' => Processes.row
        }.freeze
      end
    end
  end
end
