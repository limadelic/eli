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

  it 'keys a repeated text one time' do
    memo = described_class.memo
    allow(described_class).to receive(:key).and_call_original
    2.times { memo['CLAUDE.md'] }
    expect(described_class).to have_received(:key).once.with('CLAUDE.md')
  end
end
