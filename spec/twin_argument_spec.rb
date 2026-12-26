require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/twin_argument'

RSpec.describe RuboCop::Cop::Eli::TwinArgument, :config do
  include RuboCop::RSpec::ExpectOffense

  def found(source)
    inspect_source(source).map(&:message)
  end

  def msg(thing)
    format('Same argument twice: %s.', thing)
  end

  it 'finds a twin argument' do
    expect(found('Run.new([], dir, dir)')).to eq([msg('dir')])
  end

  it 'finds a twin argument with no receiver' do
    expect(found('run(dir, dir)')).to eq([msg('dir')])
  end

  it 'finds a twin argument on a csend' do
    expect(found('dude&.run(dir, dir)')).to eq([msg('dir')])
  end

  it 'finds each repeat of an argument' do
    expect(found('run(dir, dir, dir)')).to eq([msg('dir'), msg('dir')])
  end

  it 'finds only the repeated argument' do
    expect(found('run(dir, sol, dir)')).to eq([msg('dir')])
  end

  it 'accepts different arguments' do
    expect(found('run(dir, sol)')).to eq([])
  end

  it 'accepts an operator with one argument' do
    expect(found('mars + mars')).to eq([])
  end

  it 'accepts a hash argument twice' do
    expect(found('run({ a: 1 }, { a: 1 })')).to eq([])
  end

  it 'accepts a splat twice' do
    expect(found('run(*dir, *dir)')).to eq([])
  end
end
