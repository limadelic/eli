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
            expand: %w[expand_path],
            chains: {}
          }.freeze
        end
      end
    end
  end
end
