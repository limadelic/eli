require_relative '../chain'
require_relative 'clock'
require_relative 'commands'

module RuboCop
  module Cop
    module Eli
      module Ports
        module Processes
          OWNED = Clock.row[:calls]['Process'] + Commands.row[:calls]['Process']
          OBJECT_CALLS =
            Chain::OBJECT + %w[respond_to? singleton_class method methods]

          ROW = {
            consts: { '$$' => [] },
            values: [],
            calls: {
              bare: %w[fork trap at_exit],
              'Kernel' => %w[fork trap at_exit],
              'Signal' => %w[trap],
              'IO' => %w[pipe]
            },
            every: { 'Process' => OWNED + OBJECT_CALLS },
            chains: {}
          }.freeze

          def self.row = ROW
        end
      end
    end
  end
end
