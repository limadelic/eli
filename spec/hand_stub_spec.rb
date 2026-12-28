require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/hand_stub'

module RuboCop
  module Cop
    module Eli
      describe HandStub do
        include Spots

        let(:config) { Config.new('Eli/HandStub' => {}) }
        let(:cop) { described_class.new(config) }

        def found(source)
          inspect_source(source).map(&:message)
        end

        def msg(name)
          format(
            'Hand-made stub: %s; use stub, mock or dont_allow of rr.', name
          )
        end

        {
          'accepts a class in a file with no describe' => 'class Mars; end',
          'accepts a module of helper methods in a file with no describe' =>
            'module Capture; def run; end; end',
          'accepts a singleton class of self' => 'class << self; end',
          'accepts a def on self' => 'def self.name; end',
          'accepts a lambda as an argument of expect' =>
            'expect(-> { 1 }).to be_a(Proc)',
          'accepts a lambda in a variable' => 'x = -> { 1 }',
          'accepts a lambda called on the spot' => '-> { 1 }.call',
          'accepts a lambda alone in a file' => '-> { 1 }',
          'accepts a block given to a call' => 'mars.each { 1 }',
          'accepts a symbol to proc' => 'mars.map(&:name)',
          'accepts a plain def' => 'def x; 1; end',
          'accepts double on a receiver' => 'mars.double(x)',
          'accepts a class with a call and no describe' =>
            'puts 1; class Mars; end',
          'accepts a block as the body of a let' =>
            'let(:x) { mars.each { 1 } }',
          'accepts a lambda in a block that is not a let' =>
            'mars.each { -> { 1 } }',
          'accepts a describe in a module' =>
            'module Eli; RSpec.describe Blocks do; end; end',
          'accepts a describe in nested modules' =>
            'module Eli; module Reader; RSpec.describe Blocks do; ' \
              'end; end; end',
          'accepts two describes in a module' =>
            'module Eli; RSpec.describe A do; end; ' \
              'RSpec.describe B do; end; end',
          'accepts a class of describes' =>
            'class Pr; RSpec.describe Git do; end; end',
          'accepts a class of describes in a module' =>
            'module Eli; class Pr; RSpec.describe Git do; end; end; end',
          'accepts a module of describes in a class' =>
            'class Pr; module Git; RSpec.describe Done do; end; end; end',
          'accepts two describes in a class' =>
            'class Pr; RSpec.describe A do; end; RSpec.describe B do; end; end'
        }.each do |name, source|
          it(name) { expect(found(source)).to eq([]) }
        end

        {
          'finds a def in a module of describes' => [
            'module Eli; def run; end; RSpec.describe Blocks do; end; end',
            'module Eli'
          ],
          'finds an empty module next to a describe' =>
            ['module Eli; end; RSpec.describe Blocks do; end', 'module Eli'],
          'finds a constant in a module of describes' => [
            'module Eli; X = 1; RSpec.describe Blocks do; end; end',
            'module Eli'
          ],
          'finds a module inside a describe' => [
            'module Eli; RSpec.describe Blocks do; ' \
              'module Reader; end; end; end',
            'module Reader'
          ],
          'finds a class inside a describe' => [
            'RSpec.describe Pr do; class Mars; ' \
              'RSpec.describe Git do; end; end; end',
            'class Mars'
          ],
          'finds a class with a superclass of describes' => [
            'class Pr < Base; RSpec.describe Git do; end; end', 'class Pr'
          ],
          'finds a def in a class of describes' => [
            'class Pr; def run; end; RSpec.describe Git do; end; end',
            'class Pr'
          ],
          'finds a constant in a class of describes' => [
            'class Pr; X = 1; RSpec.describe Git do; end; end', 'class Pr'
          ],
          'finds an empty class next to a describe' =>
            ['class Pr; end; RSpec.describe Git do; end', 'class Pr'],
          'finds Module.new in a module of describes' => [
            'module Eli; RSpec.describe Blocks do; Module.new; end; end',
            'Module.new'
          ],
          'finds Class.new in a module of describes' => [
            'module Eli; RSpec.describe Blocks do; Class.new; end; end',
            'Class.new'
          ],
          'finds Class.new' => ['Class.new', 'Class.new'],
          'finds Class.new with a block once' =>
            ['Class.new { def x; end }', 'Class.new'],
          'finds Class.new behind two colons' => ['::Class.new', 'Class.new'],
          'finds Module.new' => ['Module.new', 'Module.new'],
          'finds Struct.new' => ['Struct.new(:a)', 'Struct.new'],
          'finds OpenStruct.new' => ['OpenStruct.new(a: 1)', 'OpenStruct.new'],
          'finds Data.define' => ['Data.define(:a)', 'Data.define'],
          'finds a class defined in the file' =>
            ['RSpec.describe Mars do; class Mars; end; end', 'class Mars'],
          'finds a module defined in the file' =>
            ['RSpec.describe Mars do; module Mars; end; end', 'module Mars'],
          'finds a singleton class of an object' =>
            ['class << mars; end', 'class << mars'],
          'finds a def on an object' => ['def mars.name; end', 'def mars.name'],
          'finds define_singleton_method' => [
            'mars.define_singleton_method(:name) { 1 }',
            'define_singleton_method'
          ],
          'finds a stabby lambda in a let' =>
            ['let(:x) { -> { 1 } }', 'lambda'],
          'finds a lambda call in a let' =>
            ['let(:x) { lambda { 1 } }', 'lambda'],
          'finds a lambda with a receiver in a let' =>
            ['let(:x) { Kernel.lambda { 1 } }', 'lambda'],
          'finds a proc in a let' => ['let(:x) { proc { 1 } }', 'proc'],
          'finds Proc.new in a let' =>
            ['let(:x) { Proc.new { 1 } }', 'Proc.new'],
          'finds a lambda in a let!' => ['let!(:x) { -> { 1 } }', 'lambda'],
          'finds a numbered lambda in a let' =>
            ['let(:x) { lambda { _1 } }', 'lambda'],
          'finds a numbered stabby lambda in a let' =>
            ['let(:x) { -> { _1 } }', 'lambda'],
          'finds a numbered proc in a let' =>
            ['let(:x) { proc { _1 } }', 'proc'],
          'finds a numbered lambda given to a call' =>
            ['mars.each(-> { _1 })', 'lambda'],
          'finds a lambda given to any call' =>
            ['mars.each(-> { 1 })', 'lambda'],
          'finds an allow once when a lambda is its argument' =>
            ['allow(-> { 1 })', 'allow'],
          'finds an allow once for its receive' =>
            ['allow(mars).to receive(:lines)', 'allow'],
          'finds a receive once for its expect' =>
            ['expect(mars).to receive(:lines)', 'receive'],
          'finds instance_variable_set on any receiver' =>
            ['mars.instance_variable_set(:@a, 1)', 'instance_variable_set'],
          'finds Minitest::Mock.new' =>
            ['Minitest::Mock.new', 'Minitest::Mock.new'],
          'finds RSpec::Mocks::Double.new' =>
            ['RSpec::Mocks::Double.new', 'RSpec::Mocks::Double.new'],
          'finds RSpec::Mocks::InstanceVerifyingDouble.new' => [
            'RSpec::Mocks::InstanceVerifyingDouble.new(x)',
            'RSpec::Mocks::InstanceVerifyingDouble.new'
          ],
          'finds RSpec::Mocks::ClassVerifyingDouble.new' => [
            'RSpec::Mocks::ClassVerifyingDouble.new(x)',
            'RSpec::Mocks::ClassVerifyingDouble.new'
          ]
        }.each do |name, (source, label)|
          it(name) { expect(found(source)).to eq([msg(label)]) }
        end

        %w[
          double instance_double class_double object_double spy instance_spy
          class_spy receive receive_messages receive_message_chain have_received
          allow allow_any_instance_of expect_any_instance_of stub_const
        ].each do |name|
          it "finds #{name} with no receiver" do
            expect(found("#{name}(x)")).to eq([msg(name)])
          end
        end

        {
          'holds the place of a factory call' =>
            ["x = 1\nClass.new", [[2, 0, 9]]]
        }.each do |name, (source, spot)|
          it(name) { expect(spots(source)).to eq(spot) }
        end
      end
    end
  end
end
