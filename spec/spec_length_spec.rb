require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/spec_length'

RSpec.describe RuboCop::Cop::Eli::SpecLength, :config do
  include RuboCop::RSpec::ExpectOffense

  let(:cop_config) { { 'Max' => 3 } }

  def found(source)
    inspect_source(source).map(&:message)
  end

  def msg(count)
    format('Spec has %d lines; the limit is %d.', count, 3)
  end

  it 'accepts a file at the limit' do
    expect(found("a\nb\nc\n")).to eq([])
  end

  it 'finds a file one over the limit' do
    expect(found("a\nb\nc\nd\n")).to eq([msg(4)])
  end

  it 'counts blank lines' do
    expect(found("a\n\nb\n\n")).to eq([msg(4)])
  end

  it 'accepts an empty file' do
    expect(found('')).to eq([])
  end

  it 'puts the offense on line 1' do
    expect(inspect_source("a\nb\nc\nd\n").map(&:line)).to eq([1])
  end
end
