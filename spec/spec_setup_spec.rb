require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/spec_setup'

RSpec.describe RuboCop::Cop::Eli::SpecSetup do
  include RuboCop::RSpec::ExpectOffense

  let(:config) { RuboCop::Config.new('Eli/SpecSetup' => {}) }
  let(:cop) { described_class.new(config) }

  def found(source)
    inspect_source(source).map(&:message)
  end

  def msg(name)
    format('Setup in an example: %s is set here.', name)
  end

  it 'finds a set inside it' do
    expect(found("it('x') { mars = 1 }")).to eq([msg('mars')])
  end

  it 'finds a set inside specify' do
    expect(found("specify('x') { mars = 1 }")).to eq([msg('mars')])
  end

  it 'finds a set inside example' do
    expect(found("example('x') { mars = 1 }")).to eq([msg('mars')])
  end

  it 'finds a set inside it with a receiver' do
    expect(found("dude.it('x') { mars = 1 }")).to eq([msg('mars')])
  end

  it 'finds a set at any depth' do
    expect(found("it('x') { [1].each { mars = 1 } }")).to eq([msg('mars')])
  end

  it 'finds each variable of a multiple assign' do
    expect(found("it('x') { mars, sol = 1, 2 }"))
      .to eq([msg('mars'), msg('sol')])
  end

  it 'finds an op assign' do
    expect(found("it('x') { mars += 1 }")).to eq([msg('mars')])
  end

  it 'accepts a set in let' do
    expect(found("let(:x) { mars = 1 }")).to eq([])
  end

  it 'accepts a set in before' do
    expect(found("before { mars = 1 }")).to eq([])
  end

  it 'accepts a set in around' do
    expect(found("around { mars = 1 }")).to eq([])
  end

  it 'accepts a set outside an example' do
    expect(found('mars = 1')).to eq([])
  end

  it 'accepts a set in a def' do
    expect(found('def x; mars = 1; end')).to eq([])
  end

  it 'accepts a block argument' do
    expect(found("it('x') { |mars| mars }")).to eq([])
  end

  it 'finds an instance set' do
    expect(found("it('x') { @mars = 1 }")).to eq([msg('@mars')])
  end

  it 'finds a global set' do
    expect(found("it('x') { $mars = 1 }")).to eq([msg('$mars')])
  end

  it 'finds a constant set' do
    expect(found("it('x') { MARS = 1 }")).to eq([msg('MARS')])
  end

  it 'finds an or assign to an instance' do
    expect(found("it('x') { @mars ||= 1 }")).to eq([msg('@mars')])
  end

  it 'accepts a bare new' do
    expect(found("it('x') { Mars.new(1) }")).to eq([])
  end

  it 'finds a set in an if' do
    expect(found("it('x') { if true then mars = 1 end }")).to eq([msg('mars')])
  end

  it 'finds a set in an expect' do
    expect(found("it('x') { expect { mars = 1 } }")).to eq([msg('mars')])
  end

  it 'finds a set in a lambda' do
    expect(found("it('x') { -> { mars = 1 } }")).to eq([msg('mars')])
  end

  it 'accepts a new inside an expect' do
    expect(found("it('x') { expect(Mars.new(1)).to be_nil }")).to eq([])
  end

  it 'accepts a set in a def inside an example' do
    expect(found("it('x') { def x; mars = 1; end }")).to eq([])
  end

  it 'finds a hash set inside it' do
    expect(found("it('x') { h[:k] = 1 }")).to eq([msg('h[:k]')])
  end

  it 'finds an attribute set inside it' do
    expect(found("it('x') { mars.name = 1 }")).to eq([msg('mars.name')])
  end

  it 'finds an attribute set with safe navigation' do
    expect(found("it('x') { mars&.name = 1 }")).to eq([msg('mars.name')])
  end

  it 'finds an or assign to an attribute' do
    expect(found("it('x') { mars.name ||= 1 }")).to eq([msg('mars.name')])
  end

  it 'finds an op assign to an attribute' do
    expect(found("it('x') { mars.name += 1 }")).to eq([msg('mars.name')])
  end

  it 'finds an or assign to a hash key' do
    expect(found("it('x') { h[:k] ||= 1 }")).to eq([msg('h[:k]')])
  end

  it 'finds an instance variable set by call' do
    expect(found("it('x') { x.instance_variable_set(:@a, 1) }"))
      .to eq([msg('x.instance_variable_set(:@a, 1)')])
  end

  it 'accepts a comparison in example' do
    expect(found("it('x') { mars.name == 1 }")).to eq([])
  end

  it 'accepts a hash set in let' do
    expect(found('let(:x) { h[:k] = 1 }')).to eq([])
  end

  it 'accepts an attribute set in a def' do
    expect(found('def x; mars.name = 1; end')).to eq([])
  end

  it 'finds an ENV set outside an example' do
    expect(found("ENV['X'] = '1'")).to eq([msg("ENV['X']")])
  end

  it 'finds an ENV set in a def' do
    expect(found("def x; ENV['X'] = '1'; end")).to eq([msg("ENV['X']")])
  end

  it 'finds an ENV set in a let' do
    expect(found("let(:x) { ENV['X'] = '1' }")).to eq([msg("ENV['X']")])
  end

  it 'finds an ENV set in a before' do
    expect(found("before { ENV['X'] ||= '1' }")).to eq([msg("ENV['X']")])
  end

  it 'finds ENV.store' do
    expect(found("ENV.store('X', '1')")).to eq([msg('ENV.store')])
  end

  it 'finds ENV.update' do
    expect(found("ENV.update('X' => '1')")).to eq([msg('ENV.update')])
  end

  it 'finds ENV.delete in a helper' do
    expect(found("def x; ENV.delete('X'); end")).to eq([msg('ENV.delete')])
  end

  it 'finds ENV.replace' do
    expect(found("ENV.replace({})")).to eq([msg('ENV.replace')])
  end

  it 'accepts an ENV read' do
    expect(found("it('x') { ENV['X'] }")).to eq([])
  end

  it 'accepts ENV.fetch' do
    expect(found("ENV.fetch('X')")).to eq([])
  end

  it 'finds a stub inside it' do
    expect(found("it('x') { stub(Mars).read { 1 } }"))
      .to eq([msg('stub(Mars)')])
  end

  it 'finds a stub! inside it' do
    expect(found("it('x') { stub!(Mars) }")).to eq([msg('stub!(Mars)')])
  end

  it 'accepts a stub in before' do
    expect(found("before { stub(Mars).read { 1 } }")).to eq([])
  end

  it 'accepts a stub in let' do
    expect(found("let(:x) { stub(Mars).read { 1 } }")).to eq([])
  end

  it 'accepts a stub in subject' do
    expect(found("subject { stub(Mars).read { 1 } }")).to eq([])
  end

  it 'accepts a mock in an example' do
    expect(found("it('x') { mock(Mars).read { 1 } }")).to eq([])
  end

  it 'accepts dont_allow in an example' do
    expect(found("it('x') { dont_allow(Mars).read }")).to eq([])
  end
end
