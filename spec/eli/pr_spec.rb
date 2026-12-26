RSpec.describe Eli::Pr do
  subject(:lines) { described_class.new(git, config, rules).lines }

  let(:git) { Object.new }
  let(:config) { Object.new }
  let(:rules) { Object.new }
  let(:refs) { Object.new }
  let(:branch) { Object.new }
  let(:strays) { Object.new }
  let(:wip) { Object.new }
  let(:done) { Object.new }
  let(:empty) { Object.new }
  let(:wip_diff) { Object.new }
  let(:names) { %w[main wip] }
  let(:extra) { ['mars'] }

  before do
    stub(git).repo? { true }
    stub(git).numstat('origin/main', 'heads/wip') { 'wip text' }
    stub(config).branches { extra }
    stub(Eli::Pr::Refs).new(git) { refs }
    stub(refs).names { names }
    stub(refs).main? { true }
    stub(refs).base { 'origin/main' }
    stub(refs).tip { |name| "heads/#{name}" }
    stub(Eli::Pr::Branch).new(git) { branch }
    stub(branch).lines { [] }
    stub(Eli::Pr::Strays).new(names, extra, rules) { strays }
    stub(strays).lines { [] }
    stub(Eli::Pr::Diff).new('') { empty }
    stub(Eli::Pr::Diff).new('wip text') { wip_diff }
    stub(Eli::Pr::Wip).new(names, wip_diff, rules) { wip }
    stub(wip).lines { [] }
    stub(Eli::Pr::Done).new(names, empty, rules) { done }
    stub(done).lines { [] }
  end

  context 'when the dir is not a git repo' do
    before { stub(git).repo? { false } }

    it 'says the dir is not a git repo' do
      expect(lines).to eq(['pr/repo is not a git repo'])
    end
  end

  context 'when main is missing' do
    before do
      stub(refs).main? { false }
      dont_allow(Eli::Pr::Branch).new
    end

    it 'says main is missing' do
      expect(lines).to eq(['pr/main is missing'])
    end

    it 'checks no branch' do expect(lines).to eq(['pr/main is missing']) end
  end

  context 'when the config is invalid' do
    before do
      stub(config).branches { raise Eli::Error, 'bad' }
      dont_allow(git).repo?
    end

    it 'raises the config error' do
      expect { lines }.to raise_error(Eli::Error, 'bad')
    end

    it 'checks no git repo' do expect { lines }.to raise_error(Eli::Error) end
  end

  it 'is clean when every part is clean' do
    expect(lines).to eq([])
  end

  context 'with a branch line' do
    before { stub(branch).lines { ['pr/branch is moon, use wip'] } }

    it 'gives the branch line' do
      expect(lines).to eq(['pr/branch is moon, use wip'])
    end
  end

  context 'with a stray line' do
    before { stub(strays).lines { ['pr/branches moon is not main'] } }

    it 'gives the stray line' do
      expect(lines).to eq(['pr/branches moon is not main'])
    end
  end

  context 'with the branch, stray, wip and done lines' do
    before do
      stub(branch).lines { ['b'] }
      stub(strays).lines { ['s'] }
      stub(wip).lines { ['w'] }
      stub(done).lines { ['d'] }
    end

    it 'gives them in that order' do
      expect(lines).to eq(%w[b s w d])
    end
  end

  context 'with done in the names' do
    let(:names) { %w[main wip done] }
    let(:done_diff) { Object.new }

    before do
      stub(refs).tip('done') { 'origin/done' }
      stub(git).numstat('origin/main', 'origin/done') { 'done text' }
      stub(Eli::Pr::Diff).new('done text') { done_diff }
      stub(Eli::Pr::Done).new(names, done_diff, rules) { done }
      stub(done).lines { ['pr/size done has 101 files, max is 100'] }
    end

    it 'gives the done lines from the origin done tip' do
      expect(lines).to eq(['pr/size done has 101 files, max is 100'])
    end
  end

  context 'with wip' do
    before { stub(wip).lines { ['pr/size wip has 101 files and no done'] } }

    it 'gives the wip lines' do
      expect(lines).to eq(['pr/size wip has 101 files and no done'])
    end
  end

  context 'when wip is not there' do
    let(:names) { %w[main moon] }

    before do
      stub(Eli::Pr::Wip).new(names, empty, rules) { wip }
      dont_allow(git).numstat('origin/main', 'heads/wip')
    end

    it 'makes no diff of wip' do expect(lines).to eq([]) end
  end

  context 'with the config branches' do
    before { mock(Eli::Pr::Strays).new(names, extra, rules) { strays } }

    it 'gives the config branches to strays' do expect(lines).to eq([]) end
  end

  context 'with a stale local main' do
    before do
      stub(refs).base { 'heads/main' }
      mock(git).numstat('heads/main', 'heads/wip') { 'wip text' }
    end

    it 'sizes wip from the base of refs' do expect(lines).to eq([]) end
  end

  context 'when the pr template is bad' do
    before do
      stub(Eli::Template).new('pr', Eli::Pr::Rules) { raise Eli::Error, 'bad' }
    end

    it 'reads the pr template before any git check' do
      expect { described_class.new(git, config) }.to raise_error(Eli::Error)
    end
  end

  context 'when the dir is checked' do
    let(:pr) { Object.new }

    before do
      stub(Eli::Git).new('/moon') { git }
      stub(Eli::Settings::Config).new('/moon') { config }
      stub(Eli::Pr).new(git, config) { pr }
      stub(pr).lines { ['pr/repo is not a git repo'] }
    end

    it 'gives the lines of the dir' do
      expect(Eli::Pr.check('/moon')).to eq(['pr/repo is not a git repo'])
    end
  end
end
