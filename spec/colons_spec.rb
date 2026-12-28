require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/colons'

module RuboCop
  module Cop
    module Eli
      describe Colons do
        let(:file) { 'lib/eli/cli.rb' }
        let(:cop_config) { { 'Outside' => %w[Errno File] } }
        let(:port_config) do
          { 'Adapters' => { 'commands' => ['lib/eli/git.rb'] } }
        end
        let(:config) do
          Config.new('Eli/Colons' => cop_config, 'Eli/Port' => port_config)
        end
        let(:cop) { described_class.new(config) }

        def found(source)
          inspect_source(source, file).map(&:message)
        end

        def msgs(*things)
          things.map { |thing| "no ::, #{thing}" }
        end

        context 'finds each outermost path' do
          {
            'nested path, one offense' =>
              ['Dude::Job::Find', 'Dude::Job::Find'],
            'colons root' => ['::File', '::File'],
            'superclass' => ['class A < Dude::Base; end', 'Dude::Base'],
            'class name' => ['class A::B; end', 'A::B'],
            'scoped assignment' => ['A::B = 1', 'A::B'],
            'nested scoped assignment, one offense' =>
              ['A::B::C = 1', 'A::B::C'],
            'Outside assignment outside adapter' =>
              ['File::FOO = 1', 'File::FOO'],
            'parameter default' => ['def go(x = Dude::Job); end', 'Dude::Job'],
            'hidden const' => ['Missing = Errno::ENOENT', 'Errno::ENOENT'],
            'dynamic root' => ['self.class::RULE', 'self.class::RULE'],
            'Ruby name outside adapter' => ['Errno::ENOENT', 'Errno::ENOENT'],
            'our name as receiver' => ['Dude::Job.find(x)', 'Dude::Job']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'accepts with no colons' do
          {
            'plain const' => 'Dude',
            'method call' => 'Dude.job(x)',
            'string' => "'Dude::Job'",
            'symbol' => ':Dude',
            'comment' => '# Dude::Job'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'with an adapter of commands' do
          let(:file) { 'lib/eli/git.rb' }

          {
            'adapter Ruby name' => 'Errno::ENOENT',
            'adapter Ruby default' => 'def go(x = File::SEPARATOR); end',
            'adapter colons root' => '::File',
            'adapter Outside assignment' => 'File::FOO = 1'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }

          {
            'adapter our name' => ['Dude::Job::Find', 'Dude::Job::Find'],
            'adapter other name' => ['Mars::Job.run', 'Mars::Job'],
            'adapter dynamic root' => ['self.class::RULE', 'self.class::RULE']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'with a glob adapter of commands' do
          let(:port_config) do
            { 'Adapters' => { 'commands' => ['lib/eli/*.rb'] } }
          end

          it('frees the Ruby name') { expect(found('Errno::ENOENT')).to eq([]) }
        end
      end
    end
  end
end
