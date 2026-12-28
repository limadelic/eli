module RuboCop
  module Cop
    module Eli
      module Ports
        module Processes
          ROW = {
            consts: { '$$' => [] },
            values: [],
            calls: {
              bare: %w[fork trap at_exit],
              'Kernel' => %w[fork trap at_exit],
              'Process' => %w[
                fork kill pid ppid wait wait2 waitpid waitpid2 waitall
                detach daemon setsid
              ],
              'Signal' => %w[trap],
              'IO' => %w[pipe]
            },
            chains: {}
          }.freeze

          def self.row = ROW
        end
      end
    end
  end
end
