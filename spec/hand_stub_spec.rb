require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/hand_stub'

RSpec.describe RuboCop::Cop::Eli::HandStub do
  include RuboCop::RSpec::ExpectOffense

  let(:config) { RuboCop::Config.new('Eli/HandStub' => {}) }
  let(:cop) { described_class.new(config) }

  def found(source)
    inspect_source(source).map(&:message)
  end

  def msg(name)
    format('Hand-made stub: %s; use stub, mock or dont_allow of rr.', name)
  end

  it 'finds Class.new' do
    expect(found('Class.new')).to eq([msg('Class.new')])
  end

  it 'finds Class.new with a block once' do
    expect(found('Class.new { def x; end }')).to eq([msg('Class.new')])
  end

  it 'finds Class.new behind two colons' do
    expect(found('::Class.new')).to eq([msg('Class.new')])
  end

  it 'finds Module.new' do
    expect(found('Module.new')).to eq([msg('Module.new')])
  end

  it 'finds Struct.new' do
    expect(found('Struct.new(:a)')).to eq([msg('Struct.new')])
  end

  it 'finds OpenStruct.new' do
    expect(found('OpenStruct.new(a: 1)')).to eq([msg('OpenStruct.new')])
  end

  it 'finds Data.define' do
    expect(found('Data.define(:a)')).to eq([msg('Data.define')])
  end

  it 'finds a class defined in the file' do
    expect(found('RSpec.describe Mars do; class Mars; end; end'))
      .to eq([msg('class Mars')])
  end

  it 'finds a module defined in the file' do
    expect(found('RSpec.describe Mars do; module Mars; end; end'))
      .to eq([msg('module Mars')])
  end

  it 'accepts a module of helper methods in a file with no describe' do
    expect(found('module Capture; def run; end; end')).to eq([])
  end

  it 'accepts a class in a file with no describe' do
    expect(found('class Mars; end')).to eq([])
  end

  it 'finds a singleton class of an object' do
    expect(found('class << mars; end')).to eq([msg('class << mars')])
  end

  it 'accepts a singleton class of self' do
    expect(found('class << self; end')).to eq([])
  end

  it 'finds a def on an object' do
    expect(found('def mars.name; end')).to eq([msg('def mars.name')])
  end

  it 'accepts a def on self' do
    expect(found('def self.name; end')).to eq([])
  end

  it 'finds define_singleton_method' do
    expect(found('mars.define_singleton_method(:name) { 1 }'))
      .to eq([msg('define_singleton_method')])
  end

  it 'finds a stabby lambda in a let' do
    expect(found('let(:x) { -> { 1 } }')).to eq([msg('lambda')])
  end

  it 'finds a lambda call in a let' do
    expect(found('let(:x) { lambda { 1 } }')).to eq([msg('lambda')])
  end

  it 'finds a proc in a let' do
    expect(found('let(:x) { proc { 1 } }')).to eq([msg('proc')])
  end

  it 'finds Proc.new in a let' do
    expect(found('let(:x) { Proc.new { 1 } }')).to eq([msg('Proc.new')])
  end

  it 'finds an allow once when a lambda is its argument' do
    expect(found('allow(-> { 1 })')).to eq([msg('allow')])
  end

  it 'accepts a lambda as an argument of expect' do
    expect(found('expect(-> { 1 }).to be_a(Proc)')).to eq([])
  end

  it 'accepts a lambda in a variable' do
    expect(found('x = -> { 1 }')).to eq([])
  end

  it 'accepts a lambda called on the spot' do
    expect(found('-> { 1 }.call')).to eq([])
  end

  it 'accepts a block given to a call' do
    expect(found('mars.each { 1 }')).to eq([])
  end

  it 'accepts a symbol to proc' do
    expect(found('mars.map(&:name)')).to eq([])
  end

  it 'accepts a plain def' do
    expect(found('def x; 1; end')).to eq([])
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

  it 'accepts double on a receiver' do
    expect(found('mars.double(x)')).to eq([])
  end

  it 'finds an allow once for its receive' do
    expect(found('allow(mars).to receive(:lines)')).to eq([msg('allow')])
  end

  it 'finds a receive once for its expect' do
    expect(found('expect(mars).to receive(:lines)')).to eq([msg('receive')])
  end

  it 'finds instance_variable_set on any receiver' do
    expect(found('mars.instance_variable_set(:@a, 1)'))
      .to eq([msg('instance_variable_set')])
  end

  it 'finds Minitest::Mock.new' do
    expect(found('Minitest::Mock.new')).to eq([msg('Minitest::Mock.new')])
  end

  it 'finds RSpec::Mocks::Double.new' do
    expect(found('RSpec::Mocks::Double.new'))
      .to eq([msg('RSpec::Mocks::Double.new')])
  end

  it 'finds RSpec::Mocks::InstanceVerifyingDouble.new' do
    expect(found('RSpec::Mocks::InstanceVerifyingDouble.new(x)'))
      .to eq([msg('RSpec::Mocks::InstanceVerifyingDouble.new')])
  end

  it 'finds RSpec::Mocks::ClassVerifyingDouble.new' do
    expect(found('RSpec::Mocks::ClassVerifyingDouble.new(x)'))
      .to eq([msg('RSpec::Mocks::ClassVerifyingDouble.new')])
  end
end
