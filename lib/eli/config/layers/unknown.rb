require_relative '../keys'
require_relative 'limits'

module Eli
  module Config
    module Layers
      module Unknown
        def self.of(layer)
          found = Keys.unknown(layer.map) + Limits.unknown(layer.map['local'])
          found.map { |key| "#{layer.rel} unknown key #{key}" }
        end
      end
    end
  end
end
