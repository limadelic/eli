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

  it 'names the local branches' do
    git = instance_double(Eli::Git, heads: %w[main wip], ref?: false)

    expect(described_class.new(git).names).to eq(%w[main wip])
  end

  it 'names done too when origin has it' do
    git = instance_double(Eli::Git, heads: %w[main wip])
    allow(git).to receive(:ref?).with('done').and_return(true)

    expect(described_class.new(git).names).to eq(%w[main wip done])
  end

  it 'names done one time when there is a local done' do
    git = instance_double(Eli::Git, heads: %w[done main wip])
    allow(git).to receive(:ref?).with('done').and_return(true)

    expect(described_class.new(git).names).to eq(%w[done main wip])
  end
end
