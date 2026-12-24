RSpec.describe Eli::Pr do
  it 'says the dir is not a git repo' do
    git = instance_double(Eli::Git, repo?: false)

    expect(described_class.new(git).lines)
      .to eq(['pr/repo is not a git repo'])
  end

  it 'is clean in a git repo' do
    git = instance_double(Eli::Git, repo?: true)

    expect(described_class.new(git).lines).to eq([])
  end

  it 'checks a dir through Git' do
    git = instance_double(Eli::Git, repo?: false)
    allow(Eli::Git).to receive(:new).with('/moon').and_return(git)

    expect(described_class.check('/moon'))
      .to eq(['pr/repo is not a git repo'])
  end
end
