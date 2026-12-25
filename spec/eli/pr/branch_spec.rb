RSpec.describe Eli::Pr::Branch do
  def lines_on(name)
    git = instance_double(Eli::Git, branch: name)

    described_class.new(git).lines
  end

  it 'is clean on wip' do
    expect(lines_on('wip')).to eq([])
  end

  it 'says another branch is not wip' do
    expect(lines_on('moon')).to eq(['pr/branch is moon, use wip'])
  end

  it 'says main is not wip' do
    expect(lines_on('main')).to eq(['pr/branch is main, use wip'])
  end

  it 'says a detached HEAD is detached' do
    expect(lines_on('')).to eq(['pr/branch is detached, use wip'])
  end
end
