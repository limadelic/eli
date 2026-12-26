require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/expect_text'

RSpec.describe RuboCop::Cop::Eli::ExpectText, :config do
  include RuboCop::RSpec::ExpectOffense

  def found(source)
    inspect_source(source).map(&:message)
  end

  def msg
    'Glued text in an expect; compare plain text.'
  end

  it 'finds glue in the expect argument' do
    expect(found('expect("#{mars}").to eq(1)')).to eq([msg])
  end

  it 'finds glue in the expect block' do
    expect(found('expect { raise("#{mars}") }.to raise_error')).to eq([msg])
  end

  it 'finds glue in a to matcher' do
    expect(found('expect(mars).to eq("#{sol}")')).to eq([msg])
  end

  it 'finds glue in a not_to matcher' do
    expect(found('expect(mars).not_to eq("#{sol}")')).to eq([msg])
  end

  it 'finds glue in a to_not matcher' do
    expect(found('expect(mars).to_not eq("#{sol}")')).to eq([msg])
  end

  it 'finds glue in a chained matcher' do
    expect(found('expect(mars).to eq(1).and eq("#{sol}")')).to eq([msg])
  end

  it 'finds glue in a heredoc' do
    expect(found("expect(mars).to eq(<<~TXT)\n\#{sol}\nTXT")).to eq([msg])
  end

  it 'finds one offense for two fields in one string' do
    expect(found('expect(mars).to eq("#{sol}#{moon}")')).to eq([msg])
  end

  it 'accepts plain text in an expect' do
    expect(found('expect(mars).to eq("sol")')).to eq([])
  end

  it 'accepts glued literals with a backslash' do
    expect(found("expect(mars).to eq('a' \\\n'b')")).to eq([])
  end

  it 'accepts glue in a let' do
    expect(found('let(:x) { "#{mars}" }')).to eq([])
  end

  it 'accepts glue in a def' do
    expect(found('def x; "#{mars}"; end')).to eq([])
  end

  it 'accepts glue in a before' do
    expect(found('before { "#{mars}" }')).to eq([])
  end
end
