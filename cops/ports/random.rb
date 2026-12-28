module RuboCop
  module Cop
    module Eli
      module Ports
        module Random
          ROW = {
            consts: { 'SecureRandom' => [], 'Random' => [] },
            values: [],
            calls: {
              bare: %w[rand srand],
              'Kernel' => %w[rand srand]
            },
            under: %w[Random],
            any: %w[sample shuffle],
            chains: {}
          }.freeze

          def self.row = ROW
        end
      end
    end
  end
end
