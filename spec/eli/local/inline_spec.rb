RSpec.describe Eli::Local::Reader::Inline do
  it 'gives the plain words of emphasis' do
    expect(described_class.plain('*mars* moon')).to eq('mars moon')
  end

  it 'gives the words of a code span' do
    expect(described_class.plain('`mars`')).to eq('mars')
  end

  it 'gives the text of a link' do
    expect(described_class.plain('[mars](moon)')).to eq('mars')
  end

  it 'gives no words for an image' do
    expect(described_class.plain('![mars](moon)')).to eq('')
  end

  it 'gives the label words without the emphasis' do
    expect(described_class.words('**mars** [moon](sol)')).to eq(' ')
  end

  it 'reads an entity as its character' do
    expect(described_class.plain('mars &amp; moon')).to eq('mars & moon')
  end

  it 'keeps the stars of a call that are no emphasis' do
    text = 'call foo(*args, **kwargs) now'
    expect(described_class.plain(text)).to eq(text)
  end

  it 'keeps a star that opens no emphasis' do
    expect(described_class.plain('mars *moon sol*')).to eq('mars moon sol')
  end

  it 'reads a line of many stars and underscores fast' do
    text = '*_' * 20_000
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    described_class.plain(text)
    expect(Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).to be < 5
  end

  it 'reads a line of many stars fast' do
    text = '*a ' * 10_000
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    described_class.plain(text)
    expect(Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).to be < 5
  end
end
