require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/example_name'

RSpec.describe RuboCop::Cop::Eli::ExampleName, :config do
  include RuboCop::RSpec::ExpectOffense

  let(:cop_config) { { 'Max' => 3 } }

  def found(source)
    inspect_source(source).map(&:message)
  end

  def msg(count)
    format('Name has %d words; the limit is %d.', count, 3)
  end

  it 'finds a name one over the limit' do
    expect(found("it 'a b c d' do\nend")).to eq([msg(4)])
  end

  it 'accepts a name at the limit' do
    expect(found("it 'a b c' do\nend")).to eq([])
  end

  it 'finds a name in specify' do
    expect(found("specify 'a b c d' do\nend")).to eq([msg(4)])
  end

  it 'finds a name in example' do
    expect(found("example 'a b c d' do\nend")).to eq([msg(4)])
  end

  it 'accepts an it with a receiver' do
    expect(found("dude.it 'a b c d' do\nend")).to eq([])
  end

  it 'accepts describe' do
    expect(found("describe 'a b c d' do\nend")).to eq([])
  end

  it 'accepts context' do
    expect(found("context 'a b c d' do\nend")).to eq([])
  end

  it 'accepts an example with no name' do
    expect(found("it do\nend")).to eq([])
  end

  it 'counts joined literals as one name' do
    expect(found("it 'a b' \\\n  'c d' do\nend")).to eq([])
  end

  it 'counts an interpolated name by its source' do
    expect(found(%(it "a \#{mars} b c" do\nend))).to eq([msg(4)])
  end
end
