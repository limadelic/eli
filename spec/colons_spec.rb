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

        context 'finds each outermost path' do
          {
            'nested path, one offense' => [
              'Dude::Job::Find',
              'no ::, alias it at the top: Find = Dude::Job::Find'
            ],
            'colons root' => ['::File', 'no ::, ::File'],
            'superclass' => [
              'class A < Dude::Base; end',
              'no ::, include Dude or alias it at the top: Base = Dude::Base'
            ],
            'class name' => [
              'class A::B; end',
              'no ::, include A or alias it at the top: B = A::B'
            ],
            'scoped assignment' => [
              'A::B = 1',
              'no ::, include A or alias it at the top: B = A::B'
            ],
            'nested scoped assignment, one offense' => [
              'A::B::C = 1',
              'no ::, alias it at the top: C = A::B::C'
            ],
            'Outside assignment outside adapter' =>
              ['File::FOO = 1', 'no ::, File::FOO'],
            'parameter default' => [
              'def go(x = Dude::Job); end',
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'hidden const' =>
              ['Missing = Errno::ENOENT', 'no ::, Errno::ENOENT'],
            'self.class with two names' =>
              ['self.class::A::B', 'no ::, self.class::A::B'],
            'other.class root' => ['other.class::ID', 'no ::, other.class::ID'],
            'klass root' => ['klass::ID', 'no ::, klass::ID'],
            'Ruby name outside adapter' =>
              ['Errno::ENOENT', 'no ::, Errno::ENOENT'],
            'our name as receiver' => [
              'Dude::Job.find(x)',
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ]
          }.each do |name, (source, *expected)|
            it(name) { expect(found(source)).to eq(expected) }
          end
        end

        context 'finds an alias that is not at the top' do
          {
            'after a method' => [
              "class A\n  def go; end\n  Job = Dude::Job\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'inside a method' => [
              "class A\n  def go\n    Dude::Job.new\n  end\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'at the top level of the file' => [
              'Job = Dude::Job',
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'after a constant' => [
              "class A\n  X = 1\n  Job = Dude::Job\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'inside a call' => [
              "class A\n  Job = Dude::Job.new\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'over two lines' => [
              "class A\n  Job =\n    Dude::Job\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'with a leading colons' => [
              "class A\n  Job = ::Dude::Job\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'Outside alias outside adapter' => [
              "class A\n  Bad = Errno::ENOENT\nend",
              'no ::, Errno::ENOENT'
            ]
          }.each do |name, (source, *expected)|
            it(name) { expect(found(source)).to eq(expected) }
          end
        end

        context 'accepts with no colons' do
          {
            'plain const' => 'Dude',
            'method call' => 'Dude.job(x)',
            'string' => "'Dude::Job'",
            'symbol' => ':Dude',
            'comment' => '# Dude::Job',
            'self.class root' => 'self.class::RULE'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'accepts an alias at the top' do
          {
            'alias in class' => "class A\n  Job = Dude::Job\nend",
            'alias in module' => "module A\n  Job = Dude::Job\nend",
            'alias after include' =>
              "class A\n  include Dude\n  Job = Dude::Job\nend",
            'alias after extend' =>
              "class A\n  extend Dude\n  Job = Dude::Job\nend",
            'alias after alias' =>
              "class A\n  Rig = Dude::Rig\n  Job = Dude::Job\nend",
            'alias of three names' => "class A\n  Job = Dude::Job::Find\nend",
            'alias alone on one line' => 'class A; Job = Dude::Job; end'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'with an adapter of commands' do
          let(:file) { 'lib/eli/git.rb' }

          {
            'adapter Ruby name' => 'Errno::ENOENT',
            'adapter Ruby default' => 'def go(x = File::SEPARATOR); end',
            'adapter colons root' => '::File',
            'adapter Outside assignment' => 'File::FOO = 1',
            'adapter Outside alias' => "class A\n  Bad = Errno::ENOENT\nend"
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }

          {
            'adapter our name' => [
              'Dude::Job::Find',
              'no ::, alias it at the top: Find = Dude::Job::Find'
            ],
            'adapter other name' => [
              'Mars::Job.run',
              'no ::, include Mars or alias it at the top: Job = Mars::Job'
            ],
            'adapter klass root' => ['klass::ID', 'no ::, klass::ID']
          }.each do |name, (source, *expected)|
            it(name) { expect(found(source)).to eq(expected) }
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
