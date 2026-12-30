require_relative '../../../support/port_check'

module RuboCop
  module Cop
    module Eli
      describe Port do
        include_context 'with port check'

        let(:port) { 'network' }

        context 'network finds with no Adapters' do
          {
            'Net::HTTP get' => ['Net::HTTP.get(x)', 'Net::HTTP.get'],
            'Net under Net::HTTP' =>
              ['Net::HTTP::Get.new(x)', 'Net::HTTP::Get.new'],
            'Net::SMTP' => ['Net::SMTP.new(x)', 'Net::SMTP.new'],
            'TCPSocket' => ['TCPSocket.new(x, y)', 'TCPSocket.new'],
            'TCPServer' => ['TCPServer.new(x)', 'TCPServer.new'],
            'UDPSocket' => ['UDPSocket.new', 'UDPSocket.new'],
            'UNIXSocket' => ['UNIXSocket.new(x)', 'UNIXSocket.new'],
            'UNIXServer' => ['UNIXServer.new(x)', 'UNIXServer.new'],
            'Socket' => ['Socket.tcp(x, y)', 'Socket.tcp'],
            'Addrinfo' => ['Addrinfo.tcp(x, y)', 'Addrinfo.tcp'],
            'Resolv' => ['Resolv.getaddress(x)', 'Resolv.getaddress'],
            'OpenSSL::SSL' =>
              ['OpenSSL::SSL::SSLSocket.new(x)', 'OpenSSL::SSL::SSLSocket.new'],
            'URI open' => ['URI.open(x)', 'URI.open'],
            'TCPSocket as value' => ['run(io: TCPSocket)', 'TCPSocket'],
            'Net::HTTP as default' =>
              ['def go(http: Net::HTTP); end', 'Net::HTTP'],
            'Net::SMTP as value' => ['run(smtp: Net::SMTP)', 'Net::SMTP'],
            'Socket option' => ['Socket::Option.int(x)', 'Socket::Option.int'],
            'Resolv class as value' => ['run(dns: Resolv::DNS)', 'Resolv::DNS'],
            'SSLSocket as value' =>
              ['run(sock: OpenSSL::SSL::SSLSocket)', 'OpenSSL::SSL::SSLSocket']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'network accepts with no Adapters' do
          {
            'URI parse' => 'URI.parse(x)',
            'injected socket' => '@socket.connect(x)',
            'string' => "'TCPSocket.new(x)'",
            'rescue Net error' => 'begin; x; rescue Net::OpenTimeout; end',
            'File NULL value' => 'run(err: File::NULL)',
            'File SEPARATOR value' => 'run(sep: File::SEPARATOR)'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end
      end
    end
  end
end
