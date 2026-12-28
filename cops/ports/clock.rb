module RuboCop
  module Cop
    module Eli
      module Ports
        module Clock
          ROW = {
            consts: {},
            values: %w[Time Date DateTime],
            calls: {
              bare: %w[sleep],
              'self' => %w[sleep],
              'Kernel' => %w[sleep],
              'Process' => %w[clock_gettime],
              'Time' => %w[now],
              'Date' => %w[today],
              'DateTime' => %w[now],
              'Timeout' => %w[timeout]
            },
            empty: { 'Time' => %w[new] },
            chains: {}
          }.freeze

          def self.row = ROW
        end
      end
    end
  end
end
