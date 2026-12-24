RSpec.describe Eli::Pr::Refs do
  it 'has main when there is a local main' do
    git = instance_double(Eli::Git, heads: %w[main wip], ref?: false)

    expect(described_class.new(git).main?).to be(true)
  end

  it 'has main when there is only an origin main' do
    git = instance_double(Eli::Git, heads: %w[wip], ref?: true)

    expect(described_class.new(git).main?).to be(true)
  end

  it 'has no main when there is none' do
    git = instance_double(Eli::Git, heads: %w[wip], ref?: false)

    expect(described_class.new(git).main?).to be(false)
  end
end
