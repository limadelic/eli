require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/spec_setup'

RSpec.describe RuboCop::Cop::Eli::SpecSetup, :config do
  include RuboCop::RSpec::ExpectOffense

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
end
