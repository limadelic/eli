require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/example_length'

RSpec.describe RuboCop::Cop::Eli::ExampleLength do
  include RuboCop::RSpec::ExpectOffense

  let(:cop_config) { { 'Max' => 5, 'Warn' => 3 } }
  let(:config) { RuboCop::Config.new('Eli/ExampleLength' => cop_config) }
  let(:cop) { described_class.new(config) }

  def found(source)
    inspect_source(source).map { |o| [o.message, o.severity.name] }
  end

  def block(count, name = 'it')
    body = Array.new(count, 'mars = 1')
    ["#{name} 'mars' do", *body, 'end'].join("\n")
  end

  def error(count)
    ["Example has #{count} lines; the limit is 5.", :error]
  end

  def info(count)
    ["Example has #{count} lines; more than 3 is rare.", :info]
  end

  it 'accepts an example of 3 lines' do
    expect(found(block(3))).to eq([])
  end

  it 'gives an info on 4 lines' do
    expect(found(block(4))).to eq([info(4)])
  end

  it 'gives an info on 5 lines' do
    expect(found(block(5))).to eq([info(5)])
  end

  it 'gives an error on 6 lines' do
    expect(found(block(6))).to eq([error(6)])
  end

  it 'does not count blank and comment lines' do
    source = "it 'mars' do\n  mars = 1\n\n  # moon\n  sol = 2\n\n  # sol\n  " \
             "moon = 3\n\n  # mars\nend"
    expect(found(source)).to eq([])
  end

  it 'accepts a one-line example' do
    expect(found('it { }')).to eq([])
  end

  it 'skips a before block of 6 lines' do
    expect(found(block(6, 'before'))).to eq([])
  end

  it 'checks specify and example too' do
    expect(found(block(6, 'specify'))).to eq([error(6)])
    expect(found(block(6, 'example'))).to eq([error(6)])
  end
end
