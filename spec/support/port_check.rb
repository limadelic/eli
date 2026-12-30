require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../../checks/port/port'

module RuboCop
  RSpec.shared_context 'with port check' do
    let(:file) { 'lib/eli.rb' }
    let(:cop_config) { {} }
    let(:config) { Config.new('Eli/Port' => cop_config) }
    let(:cop) { described_class.new(config) }

    def found(source)
      inspect_source(source, file).map(&:message)
    end

    def msgs(*things)
      things.map do |thing|
        format('%s port: %s outside its adapter.', port, thing)
      end
    end
  end
end
