RSpec.describe Eli::Pr::Strays do
  it 'is clean when the names are main, wip and done' do
    expect(described_class.new(%w[main wip done], []).lines).to eq([])
  end

  it 'reports one stray' do
    expect(described_class.new(%w[main wip moon], []).lines)
      .to eq(['pr/branches moon is not main, wip or done'])
  end

  it 'reports two strays in one line' do
    expect(described_class.new(%w[main moon wip sol], []).lines)
      .to eq(['pr/branches moon, sol is not main, wip or done'])
  end

  it 'is clean with a name in the extra names' do
    expect(described_class.new(%w[main wip mars], %w[mars]).lines).to eq([])
  end

  it 'lists the extra names in the allowed list' do
    expect(described_class.new(%w[main wip moon], %w[mars]).lines)
      .to eq(['pr/branches moon is not main, wip, done or mars'])
  end
end
