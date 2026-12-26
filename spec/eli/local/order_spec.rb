RSpec.describe Eli::Local::Order do
  def sorted(names)
    names.sort_by { |name| described_class.key(name) }
  end

  it 'sorts a lowercase name before its uppercase form' do
    expect(sorted(%w[CLAUDE claude])).to eq(%w[claude CLAUDE])
  end

  it 'sorts letters across case' do
    expect(sorted(%w[b A c])).to eq(%w[A b c])
  end

  it 'sorts a punctuation mark before a digit and a letter' do
    expect(sorted(%w[a1 a-b ab])).to eq(%w[a-b a1 ab])
  end

  it 'sorts an accented letter next to its base letter' do
    expect(sorted(%w[f é e])).to eq(%w[e é f])
  end

  it 'sorts an emoji after punctuation and before digits' do
    expect(sorted(%w[1 😀 -])).to eq(%w[- 😀 1])
  end

  def old_key(text)
    groups = described_class.letters(text)
    [
      described_class.ranks(groups),
      described_class.marks(groups),
      described_class.uppers(groups)
    ]
  end

  it 'takes the sort key of plain text from a table' do
    expect(described_class).not_to receive(:rank)
    described_class.key('Plain text, 42 times.')
  end

  it 'keys every ascii char as the old way does' do
    (0..127).each do |code|
      text = code.chr
      expect(described_class.key(text)).to eq(old_key(text))
    end
  end

  it 'keys mixed texts as the old way does' do
    ['CLAUDE.md', "a\tb\nc", 'Ünï 1 & two', '😀 -', ''].each do |text|
      expect(described_class.key(text)).to eq(old_key(text))
    end
  end

  it 'keys a repeated text one time' do
    memo = described_class.memo
    allow(described_class).to receive(:key).and_call_original
    2.times { memo['CLAUDE.md'] }
    expect(described_class).to have_received(:key).once.with('CLAUDE.md')
  end
end
