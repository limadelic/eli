require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/nested_array'

RSpec.describe RuboCop::Cop::Eli::NestedArray, :config do
  include RuboCop::RSpec::ExpectOffense

  def found(source)
    inspect_source(source).map(&:message)
  end

  def msg
    'Array in an array as argument; give it a name.'
  end

  it 'finds an array in an array argument' do
    expect(found('hits([[:skill, path]])')).to eq([msg])
  end

  it 'finds an array in an array argument on a csend' do
    expect(found('dude&.hits([[:skill, path]])')).to eq([msg])
  end

  it 'finds an array in an array argument with a receiver' do
    expect(found('Run.new([[:skill, path]])')).to eq([msg])
  end

  it 'finds one offense per argument' do
    expect(found('run([[mars]], [[sol]])')).to eq([msg, msg])
  end

  it 'accepts a flat array argument' do
    expect(found('run([:skill, path])')).to eq([])
  end

  it 'accepts a %w array argument' do
    expect(found('run(%w[skill path])')).to eq([])
  end

  it 'accepts an array of arrays that is not an argument' do
    expect(found('names = [[:skill, path]]')).to eq([])
  end

  it 'accepts an array of arrays in a def body' do
    expect(found('def hits; [[:skill, path]]; end')).to eq([])
  end
end
