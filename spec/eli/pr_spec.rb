RSpec.describe Eli::Pr do
  it 'says the dir is not a git repo' do
    git = instance_double(Eli::Git, repo?: false)

    expect(described_class.new(git).lines)
      .to eq(['pr/repo is not a git repo'])
  end

  it 'is clean in a git repo on wip' do
    git = instance_double(Eli::Git, repo?: true, branch: 'wip')

    expect(described_class.new(git).lines).to eq([])
  end

  it 'gives the branch line in a git repo off wip' do
    git = instance_double(Eli::Git, repo?: true, branch: 'moon')

    expect(described_class.new(git).lines)
      .to eq(['pr/branch is moon, use wip'])
  end

  it 'checks a dir through Git' do
    git = instance_double(Eli::Git, repo?: false)
    allow(Eli::Git).to receive(:new).with('/moon').and_return(git)

    expect(described_class.check('/moon'))
      .to eq(['pr/repo is not a git repo'])
  end
end
