module RuboCop
  module Cop
    module Eli
      module Ports
        module Network
          ROW = {
            consts: {
              'Net' => [], 'TCPSocket' => [], 'TCPServer' => [],
              'UDPSocket' => [], 'UNIXSocket' => [], 'UNIXServer' => [],
              'Socket' => [], 'Addrinfo' => [], 'Resolv' => [],
              'OpenSSL::SSL' => []
            },
            values: [],
            calls: { 'URI' => %w[open] },
            under: %w[Net Resolv OpenSSL::SSL Socket],
            chains: {}
          }.freeze

          def self.row = ROW
        end
      end
    end
  end
end
