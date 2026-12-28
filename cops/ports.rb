module RuboCop
  module Cop
    module Eli
      module Ports
        TABLE = {
          'commands' => {
            consts: { 'Open3' => [], 'PTY' => [] },
            values: %w[Kernel Process],
            calls: {
              'bare' => %w[system spawn exec popen `],
              'self' => %w[system spawn exec],
              'Kernel' => %w[system spawn exec `],
              'Process' => %w[system spawn exec],
              'IO' => %w[popen]
            }
          }
        }.freeze
      end
    end
  end
end
