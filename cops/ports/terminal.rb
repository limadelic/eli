module RuboCop
  module Cop
    module Eli
      module Ports
        module Terminal
          ROW = {
            consts: {
              'ARGF' => [], 'ARGV' => [], 'Readline' => [], 'Reline' => [],
              '$stdout' => [], '$stderr' => [], '$stdin' => [],
              'STDOUT' => [], 'STDERR' => [], 'STDIN' => []
            },
            values: [],
            calls: {
              bare: %w[
                puts print p pp putc printf warn abort
                exit exit! gets readline readlines
              ],
              'self' => %w[
                puts print p pp putc printf warn abort
                exit exit! gets readline readlines
              ],
              'Kernel' => %w[
                puts print p pp putc printf warn abort
                exit exit! gets readline readlines
              ],
              'IO' => %w[console]
            },
            under: %w[Readline Reline],
            chains: {}
          }.freeze

          def self.row = ROW
        end
      end
    end
  end
end
