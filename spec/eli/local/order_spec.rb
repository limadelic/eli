RSpec.describe Eli::Local::Order do
  let(:ascii) { (0..127).map(&:chr) }
  let(:mixed) { ['CLAUDE.md', "a\tb\nc", 'Ünï 1 & two', '😀 -', ''] }
  let(:memo) { described_class.memo }

  def sorted(names)
    names.sort_by { |name| described_class.key(name) }
  end

  def keys(texts)
    texts.map { |text| described_class.key(text) }
  end

  def old_keys(texts)
    texts.map { |text| old_key(text) }
  end

  def old_key(text)
    groups = described_class.letters(text)
    [
      described_class.ranks(groups),
      described_class.marks(groups),
      described_class.uppers(groups)
    ]
  end

  it 'sorts a lowercase name before its uppercase form' do
    expect(sorted(%w[CLAUDE claude])).to eq(%w[claude CLAUDE])
  end

  it 'sorts letters across case' do
    expect(sorted(%w[b A c])).to eq(%w[A b c])
  end

  it 'sorts a capital letter by its lowercase' do
    expect(sorted(%w[B a])).to eq(%w[a B])
  end

  it 'sorts a punctuation mark before a digit and a letter' do
    expect(sorted(%w[a1 a-b ab])).to eq(%w[a-b a1 ab])
  end

  it 'ranks a punctuation mark by its place in the list' do
    expect(described_class.rank('@')).to eq([0, 17])
  end

  it 'sorts an accented letter next to its base letter' do
    expect(sorted(%w[f é e])).to eq(%w[e é f])
  end

  it 'keeps a mark with its letter' do
    expect(described_class.key('é')).to eq([[[3, 101]], [[769]], [0]])
  end

  it 'ranks a symbol by its code' do
    expect(described_class.rank('😀')).to eq([1, 128512])
  end

  it 'sorts an emoji after punctuation and before digits' do
    expect(sorted(%w[1 😀 -])).to eq(%w[- 😀 1])
  end

  context 'with plain text' do
    let(:text) { 'Plain text, 42 times.' }

    before do
      dont_allow(described_class).rank
    end

    it 'takes the sort key of plain text from a table' do
      described_class.key(text)
    end
  end

  it 'keys every ascii char as the old way does' do
    expect(keys(ascii)).to eq(old_keys(ascii))
  end

  it 'keys mixed texts as the old way does' do
    expect(keys(mixed)).to eq(old_keys(mixed))
  end

  context 'with a repeated text' do
    before do
      mock(described_class).key('CLAUDE.md') { [] }
    end

    it 'keys a repeated text one time' do
      2.times { memo['CLAUDE.md'] }
    end
  end
end
