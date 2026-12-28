module RuboCop
  module Cop
    module Eli
      module Ports
        module Env
          ROW = {
            consts: { 'ENV' => [] },
            values: [],
            calls: {},
            chains: {}
          }.freeze

          def self.row = ROW
        end
      end
    end
  end
end
