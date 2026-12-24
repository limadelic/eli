RSpec.describe Eli::Pr do
  it 'says the dir is not a git repo' do
    git = instance_double(Eli::Git, repo?: false)

    expect(described_class.new(git).lines)
      .to eq(['pr/repo is not a git repo'])
  end

  it 'says main is missing with no main and no branch line' do
    git = instance_double(Eli::Git, repo?: true, heads: %w[moon], ref?: false)

    expect(described_class.new(git).lines).to eq(['pr/main is missing'])
  end

  it 'is clean in a git repo on wip' do
    git = instance_double(Eli::Git, repo?: true, branch: 'wip',
                          heads: %w[main wip], ref?: false)

    expect(described_class.new(git).lines).to eq([])
  end

  it 'gives the branch line in a git repo off wip' do
    git = instance_double(Eli::Git, repo?: true, branch: 'moon',
                          heads: %w[main moon], ref?: false)

    expect(described_class.new(git).lines)
      .to eq(['pr/branch is moon, use wip',
              'pr/branches moon is not main, wip or done'])
  end

  it 'gives the stray line alone on wip' do
    git = instance_double(Eli::Git, repo?: true, branch: 'wip',
                          heads: %w[main wip moon], ref?: false)

    expect(described_class.new(git).lines)
      .to eq(['pr/branches moon is not main, wip or done'])
  end

  it 'gives the branch line before the stray line' do
    git = instance_double(Eli::Git, repo?: true, branch: 'moon',
                          heads: %w[main moon sol], ref?: false)

    expect(described_class.new(git).lines)
      .to eq(['pr/branch is moon, use wip',
              'pr/branches moon, sol is not main, wip or done'])
  end

  it 'checks a dir through Git' do
    git = instance_double(Eli::Git, repo?: false)
    allow(Eli::Git).to receive(:new).with('/moon').and_return(git)

    expect(described_class.check('/moon'))
      .to eq(['pr/repo is not a git repo'])
  end
end
