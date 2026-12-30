require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../../../checks/spec/spec_setup'

module RuboCop
  module Cop
    module Eli
      describe SpecSetup do
        include Spots

        let(:config) { Config.new('Eli/SpecSetup' => {}) }
        let(:cop) { described_class.new(config) }

        def found(source)
          inspect_source(source).map(&:message)
        end

        def msg(name)
          format('Setup in an example: %s is set here.', name)
        end

        {
          accepts: [
            ['accepts a set in let', "let(:x) { mars = 1 }"],
            ['accepts a set in before', "before { mars = 1 }"],
            ['accepts a set in around', "around { mars = 1 }"],
            ['accepts a set outside an example', 'mars = 1'],
            ['accepts a set in a def', 'def x; mars = 1; end'],
            ['accepts a block argument', "it('x') { |mars| mars }"],
            ['accepts a bare new', "it('x') { Mars.new(1) }"],
            [
              'accepts a new inside an expect',
              "it('x') { expect(Mars.new(1)).to be_nil }"
            ],
            [
              'accepts a set in a def inside an example',
              "it('x') { def x; mars = 1; end }"
            ],
            ['accepts a comparison in example', "it('x') { mars.name == 1 }"],
            ['accepts a hash set in let', 'let(:x) { h[:k] = 1 }'],
            ['accepts an attribute set in a def', 'def x; mars.name = 1; end'],
            ['accepts an ENV read', "it('x') { ENV['X'] }"],
            ['accepts ENV.fetch', "ENV.fetch('X')"],
            ['accepts a stub in before', "before { stub(Mars).read { 1 } }"],
            ['accepts a stub in let', "let(:x) { stub(Mars).read { 1 } }"],
            ['accepts a stub in subject', "subject { stub(Mars).read { 1 } }"],
            [
              'accepts a mock in an example',
              "it('x') { mock(Mars).read { 1 } }"
            ],
            [
              'accepts dont_allow in an example',
              "it('x') { dont_allow(Mars).read }"
            ],
            [
              'accepts a store on another object',
              "it('x') { mars.store(1) }"
            ],
            [
              'accepts a stub on another object',
              "it('x') { dude.stub(Mars).read { 1 } }"
            ],
            [
              'accepts a set in a self def inside an example',
              "it('x') { def self.x; mars = 1; end }"
            ],
            [
              'accepts a bare call as the last statement',
              "it('x') { no_skill }"
            ],
            [
              'accepts a bare call with a receiver before an expect',
              "it('x') { mars.go; expect(mars.state).to eq(1) }"
            ],
            [
              'accepts a bare verify after the act',
              "it('x') { mars.go; verify(mars).read }"
            ],
            [
              'accepts a bare verify before an expect',
              "it('x') { verify(mars); expect(1).to eq(1) }"
            ],
            [
              'accepts a pending before the last statement',
              "it('x') { pending; expect(1).to eq(1) }"
            ],
            [
              'accepts a skip before the last statement',
              "it('x') { skip('x'); expect(1).to eq(1) }"
            ],
            [
              'accepts a bare verify block before an expect',
              "it('x') { verify { mars }; expect(1).to eq(1) }"
            ],
            [
              'accepts an expect block before an expect',
              "it('x') { expect { mars.go }; expect(1).to eq(1) }"
            ]
          ],
          finds: [
            ['finds a set inside it', "it('x') { mars = 1 }", 'mars'],
            ['finds a set inside specify', "specify('x') { mars = 1 }", 'mars'],
            ['finds a set inside example', "example('x') { mars = 1 }", 'mars'],
            [
              'finds a set inside it with a receiver',
              "dude.it('x') { mars = 1 }", 'mars'
            ],
            [
              'finds a set at any depth',
              "it('x') { [1].each { mars = 1 } }",
              'mars'
            ],
            [
              'finds each variable of a multiple assign',
              "it('x') { mars, sol = 1, 2 }", 'mars', 'sol'
            ],
            ['finds an op assign', "it('x') { mars += 1 }", 'mars'],
            ['finds an instance set', "it('x') { @mars = 1 }", '@mars'],
            ['finds a global set', "it('x') { $mars = 1 }", '$mars'],
            ['finds a constant set', "it('x') { MARS = 1 }", 'MARS'],
            [
              'finds an or assign to an instance',
              "it('x') { @mars ||= 1 }",
              '@mars'
            ],
            [
              'finds a set in an if',
              "it('x') { if true then mars = 1 end }",
              'mars'
            ],
            [
              'finds a set in an expect',
              "it('x') { expect { mars = 1 } }",
              'mars'
            ],
            ['finds a set in a lambda', "it('x') { -> { mars = 1 } }", 'mars'],
            ['finds a hash set inside it', "it('x') { h[:k] = 1 }", 'h[:k]'],
            [
              'finds an attribute set inside it',
              "it('x') { mars.name = 1 }", 'mars.name'
            ],
            [
              'finds an attribute set with safe navigation',
              "it('x') { mars&.name = 1 }", 'mars.name'
            ],
            [
              'finds an or assign to an attribute',
              "it('x') { mars.name ||= 1 }", 'mars.name'
            ],
            [
              'finds an op assign to an attribute',
              "it('x') { mars.name += 1 }", 'mars.name'
            ],
            [
              'finds an or assign to a hash key',
              "it('x') { h[:k] ||= 1 }",
              'h[:k]'
            ],
            [
              'finds an instance variable set by call',
              "it('x') { x.instance_variable_set(:@a, 1) }",
              'x.instance_variable_set(:@a, 1)'
            ],
            [
              'finds an ENV set outside an example',
              "ENV['X'] = '1'",
              "ENV['X']"
            ],
            [
              'finds an ENV set in a def',
              "def x; ENV['X'] = '1'; end",
              "ENV['X']"
            ],
            [
              'finds an ENV set in a let',
              "let(:x) { ENV['X'] = '1' }",
              "ENV['X']"
            ],
            [
              'finds an ENV set in a before',
              "before { ENV['X'] ||= '1' }", "ENV['X']"
            ],
            ['finds ENV.store', "ENV.store('X', '1')", 'ENV.store'],
            ['finds ENV.update', "ENV.update('X' => '1')", 'ENV.update'],
            [
              'finds ENV.delete in a helper',
              "def x; ENV.delete('X'); end", 'ENV.delete'
            ],
            ['finds ENV.replace', 'ENV.replace({})', 'ENV.replace'],
            [
              'finds a stub inside it',
              "it('x') { stub(Mars).read { 1 } }", 'stub(Mars)'
            ],
            [
              'finds a stub! inside it',
              "it('x') { stub!(Mars) }",
              'stub!(Mars)'
            ],
            ['finds a class variable set', "it('x') { @@mars = 1 }", '@@mars'],
            [
              'finds a hash set with two keys',
              "it('x') { h[:a, :b] = 1 }", 'h[:a, :b]'
            ],
            [
              'finds a bare call before an expect',
              "it('x') { no_skill; expect(result).to eq([1, out, '']) }",
              'no_skill'
            ],
            [
              'finds a bare call before an expect on more lines',
              "it('x') do\n  no_skill\n  expect(result).to eq(1)\nend",
              'no_skill'
            ],
            [
              'finds a bare call with args before an expect',
              "it('x') { setup(1, 2); expect(x).to eq(1) }", 'setup'
            ],
            [
              'finds a bare call with a block before an expect',
              "it('i') { travel(1) { x }; expect(1).to eq(1) }", 'travel'
            ],
            [
              'finds a stub with a block once before an expect',
              "it('x') { stub(Mars).go { 1 }; expect(1).to eq(1) }",
              'stub(Mars)'
            ]
          ]
        }.each_value do |rows|
          rows.each do |name, source, *names|
            it(name) { expect(found(source)).to eq(names.map(&method(:msg))) }
          end
        end

        {
          'holds the place of a set' =>
            ["x = 1\nit('x') { mars = 1 }", [[2, 10, 8]]],
          'holds the place of an attribute set' =>
            ["x = 1\nit('x') { mars.name = 1 }", [[2, 10, 13]]]
        }.each do |name, (source, spot)|
          it(name) { expect(spots(source)).to eq(spot) }
        end
      end
    end
  end
end
