module RuboCop
  module Cop
    module Eli
      module Ports
        module Home
          ROW = {
            consts: {},
            values: [],
            calls: {
              'Dir' => %w[home pwd getwd chdir],
              'Etc' => %w[getlogin getpwuid],
              'Pathname' => %w[pwd getwd]
            },
            tilde: { 'File' => %w[expand_path], 'Pathname' => %w[expand_path] },
            chains: {}
          }.freeze

          def self.row = ROW
        end
      end
    end
  end
end
