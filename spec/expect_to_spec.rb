require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/expect_to'

RSpec.describe RuboCop::Cop::Eli::ExpectTo do
  include RuboCop::RSpec::ExpectOffense

  let(:cop_config) { { 'Max' => 80 } }
  let(:config) { RuboCop::Config.new('Eli/ExpectTo' => cop_config) }
  let(:cop) { described_class.new(config) }
  let(:call_text) do
    'lines_of(folder_one_more_time, folder_two_more_time_here_now)'
  end
  let(:long) do
    "expect(lines_of(folder_one_more_time)).to " \
      "eq([says(folder, 'a long text line here')])"
  end

  def found(source)
    inspect_source(source).map(&:message)
  end

  def fault(max = 80)
    format(described_class::MESSAGE, max)
  end

  it 'accepts a statement that fits on one line' do
    expect(found('expect(x).to eq(1)')).to eq([])
  end

  it 'flags a long one line statement' do
    expect(found(long)).to eq([fault])
  end

  it 'accepts a long statement with .to first on its line' do
    source = "expect(lines_of(folder_one_more_time))\n" \
             "  .to eq([says(folder, 'a long text line here')])"
    expect(found(source)).to eq([])
  end

  it 'flags a long statement with .to after a broken line' do
    source = "expect(lines_of(folder_one_more_time)).to eq(\n" \
             "  [says(folder, 'a long text line here')]\n" \
             ')'
    expect(found(source)).to eq([fault])
  end

  it 'accepts a broken statement that fits on one line' do
    expect(found("expect(\n  x\n).to eq(2)")).to eq([])
  end

  it 'leaves ).to after a broken expect' do
    source = "expect(\n  lines_of(folder_one_more_time)\n" \
             ").to eq([says(folder, 'a long text line here')])"
    expect(found(source)).to eq([])
  end

  it 'flags not_to and to_not' do
    expect(found(long.sub('.to ', '.not_to '))).to eq([fault])
    expect(found(long.sub('.to ', '.to_not '))).to eq([fault])
  end

  it 'flags a long one line block expect' do
    source = 'expect { lines_of(folder_one_more_time)' \
             '.fetch(say_it_longer_than_before) }.to raise_error'
    expect(found(source)).to eq([fault])
  end

  it 'skips a multi line do block' do
    source = "expect do\n" \
             "  lines_of(folder_one_more_time)\n" \
             "    .fetch(say_it_longer_than_before)\n" \
             'end.to raise_error'
    expect(found(source)).to eq([])
  end

  it 'skips a heredoc argument' do
    source = "expect(#{call_text}).to eq(<<~TEXT)\n  a text\nTEXT"
    expect(found(source)).to eq([])
  end

  it 'ignores a long statement that is not expect' do
    expect(found(long.sub('expect', 'foo'))).to eq([])
  end

  context 'with a smaller Max' do
    let(:cop_config) { { 'Max' => 20 } }

    it 'flags a statement over Max' do
      expect(found('expect(x).to eq(1234567)')).to eq([fault(20)])
    end

    it 'counts the indentation' do
      expect(found("#{' ' * 12}expect(x).to eq(1)")).to eq([fault(20)])
    end
  end
end
