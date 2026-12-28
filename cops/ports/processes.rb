require_relative 'clock'
require_relative 'commands'

module RuboCop
  module Cop
    module Eli
      module Ports
        module Processes
          OWNED = Clock.row[:calls]['Process'] + Commands.row[:calls]['Process']

          ROW = {
            consts: { '$$' => [] },
            values: [],
            calls: {
              bare: %w[fork trap at_exit],
              'Kernel' => %w[fork trap at_exit],
              'Signal' => %w[trap],
              'IO' => %w[pipe]
            },
            every: { 'Process' => OWNED + %w[respond_to?] },
            chains: {}
          }.freeze

          def self.row = ROW
        end
      end
    end
  end
end
