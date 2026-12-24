RSpec.describe Eli::Git do
  it 'gives the current branch' do
    allow(Open3).to receive(:capture3)
      .with('git', '-C', '/moon', 'branch', '--show-current')
      .and_return(["wip\n", '', nil])

    expect(described_class.new('/moon').branch).to eq('wip')
  end

  it 'gives an empty name on a detached HEAD' do
    allow(Open3).to receive(:capture3)
      .with('git', '-C', '/moon', 'branch', '--show-current')
      .and_return(["\n", '', nil])

    expect(described_class.new('/moon').branch).to eq('')
  end
end
