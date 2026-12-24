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
end
