module Eli
  RSpec.describe Pr::Run do
    let(:error) { Output::Error }
    subject(:lines) { described_class.new(git, config, rules).lines }

    let(:git) { Object.new }
    let(:config) { Object.new }
    let(:rules) { Object.new }
    let(:lost) { Object.new }
    let(:lost_lines) { [] }
    let(:refs) { Object.new }
    let(:branch) { Object.new }
    let(:stray) { Object.new }
    let(:wip) { Object.new }
    let(:done) { Object.new }
    let(:empty) { Object.new }
    let(:with_files) { Object.new }
    let(:wip_size) { Object.new }
    let(:done_size) { empty }
    let(:repo) { true }
    let(:main) { true }
    let(:shallow) { false }
    let(:hint) do
      'pr/repo is shallow, run git fetch --unshallow origin ' \
        "'+refs/heads/*:refs/remotes/origin/*'"
    end
    let(:no_base) { 'git diff: origin/main...heads/wip: no merge base' }
    let(:base) { 'origin/main' }
    let(:names) { %w[main wip] }
    let(:extra) { ['mars'] }
    let(:branches) { extra }
    let(:wip_text) { 'wip text' }
    let(:wip_numstat) { wip_text }
    let(:done_tip) { 'origin/done' }
    let(:done_text) { 'done text' }
    let(:branch_lines) { [] }
    let(:stray_lines) { [] }
    let(:wip_lines) { [] }
    let(:done_lines) { [] }
    let(:answer) { [] }

    before do
      stub(empty).files { 0 }
      stub(with_files).files { 1 }
      stub(git).repo? { repo }
      stub(git).numstat(base, 'heads/wip') { wip_numstat }
      stub(git).numstat(base, done_tip) { done_text }
      stub(config).branches { branches }
      stub(Pr::Refs).new(git) { refs }
      stub(refs).names { names }
      stub(refs).main? { main }
      stub(git).shallow? { shallow }
      stub(refs).base { base }
      stub(refs).tip('wip') { 'heads/wip' }
      stub(refs).tip('done') { done_tip }
      stub(Pr::Branch).new(git) { branch }
      stub(branch).lines { branch_lines }
      stub(Pr::Branches).new(names, extra, rules) { stray }
      stub(stray).lines { stray_lines }
      stub(Pr::Size).new('') { empty }
      stub(Pr::Size).new(wip_text) { wip_size }
      stub(Pr::Size).new(done_text) { done_size }
      stub(Pr::Wip).new(names, wip_size, rules) { wip }
      stub(wip).lines { wip_lines }
      stub(Pr::Done).new(names, done_size, rules) { done }
      stub(done).lines { done_lines }
      stub(rules).move { 50 }
      stub(Pr::Moves::Lost).new(git, base, 'heads/wip', 50) { lost }
      stub(lost).lines { lost_lines }
    end

    context 'when the dir is not a git repo' do
      let(:repo) { false }
      let(:answer) { ['pr/repo is not a git repo, run eli in a git repo'] }

      it('says the dir is not a git repo') { expect(lines).to eq(answer) }
    end

    context 'when main is missing' do
      let(:main) { false }
      let(:branch_lines) { ['pr/branch is moon, use wip'] }
      let(:answer) { ['pr/main is missing, fetch main first'] }

      it('says main is missing') { expect(lines).to eq(answer) }
      it('checks no branch') { expect(lines).to eq(answer) }
    end

    context 'when main is missing in a shallow clone' do
      let(:main) { false }
      let(:shallow) { true }
      let(:answer) { [hint] }

      it('says to unshallow the repo') { expect(lines).to eq(answer) }
    end

    context 'with no merge base in a shallow clone' do
      let(:shallow) { true }
      let(:wip_numstat) { raise error, no_base }
      let(:answer) { [hint] }

      it('says to unshallow the repo') { expect(lines).to eq(answer) }
    end

    context 'with no merge base in a full clone' do
      let(:wip_numstat) { raise error, no_base }

      it('raises') { expect { lines }.to raise_error(error, no_base) }
    end

    context 'with another git error in a shallow clone' do
      let(:shallow) { true }
      let(:corrupt) { 'git diff: loose object is corrupt' }
      let(:wip_numstat) { raise error, corrupt }

      it('raises') { expect { lines }.to raise_error(error, corrupt) }
    end

    context 'with a diff that works in a shallow clone' do
      let(:shallow) { true }

      it('gives no shallow line') { expect(lines).to eq(answer) }
    end

    context 'when the config is invalid' do
      let(:branches) { raise error, 'bad' }
      let(:repo) { raise 'git checked' }

      it('raises') { expect { lines }.to raise_error(error, 'bad') }
      it('checks no git repo') { expect { lines }.to raise_error(error) }
    end

    it('is clean when every part is clean') { expect(lines).to eq(answer) }

    context 'with a branch line' do
      let(:branch_lines) { ['pr/branch is moon, use wip'] }
      let(:answer) { ['pr/branch is moon, use wip'] }

      it('gives the branch line') { expect(lines).to eq(answer) }
    end

    context 'with a move line' do
      let(:lost_lines) { ['b.rb is a move of a.rb that git does not pair'] }
      let(:answer) { lost_lines }

      it('gives the move line') { expect(lines).to eq(answer) }
    end

    context 'with a stray line' do
      let(:stray_lines) { ['pr/branches moon is not main'] }
      let(:answer) { ['pr/branches moon is not main'] }

      it('gives the stray line') { expect(lines).to eq(answer) }
    end

    context 'with the branch, stray and wip lines' do
      let(:branch_lines) { ['b'] }
      let(:stray_lines) { ['s'] }
      let(:wip_lines) { ['w'] }
      let(:answer) { %w[b s w] }

      it('gives them in that order') { expect(lines).to eq(answer) }
    end

    context 'with the branch, stray and done lines' do
      let(:names) { %w[main wip done] }
      let(:done_size) { with_files }
      let(:branch_lines) { ['b'] }
      let(:stray_lines) { ['s'] }
      let(:done_lines) { ['d'] }
      let(:answer) { %w[b s d] }

      it('gives them in that order') { expect(lines).to eq(answer) }
    end

    context 'with done in the names' do
      let(:names) { %w[main wip done] }
      let(:done_size) { with_files }
      let(:done_lines) { ['pr/size done has 101 files, max is 100'] }
      let(:answer) { ['pr/size done has 101 files, max is 100'] }

      it('gives the done lines') { expect(lines).to eq(answer) }
    end

    context 'with an empty done and wip' do
      let(:names) { %w[main wip done] }
      let(:done_size) { empty }
      let(:no_done) { Object.new }
      let(:answer) { ['pr/size wip has 101 files and no done'] }

      before do
        stub(Pr::Wip).new(%w[main wip], wip_size, rules) { no_done }
        stub(no_done).lines { answer }
      end

      it('measures wip as if there is no done') { expect(lines).to eq(answer) }
    end

    context 'with wip' do
      let(:wip_lines) { ['pr/size wip has 101 files and no done'] }
      let(:answer) { ['pr/size wip has 101 files and no done'] }

      it('gives the wip lines') { expect(lines).to eq(answer) }
    end

    context 'when wip is not there' do
      let(:names) { %w[main moon] }
      let(:wip_size) { empty }
      let(:wip_numstat) { raise 'wip diffed' }

      it('makes no diff of wip') { expect(lines).to eq(answer) }
    end

    context 'with the config branches' do
      it('gives the config branches to strays') do
        expect(lines).to eq(answer)
      end
    end

    context 'with a stale local main' do
      let(:base) { 'heads/main' }

      it('sizes wip from the base of refs') { expect(lines).to eq(answer) }
    end

    context 'when the pr template is bad' do
      let(:made) { described_class.new(git, config) }

      before do
        stub(Config::Template).new(Pr::Rules::PATH, Pr::Rules) do
          raise error
        end
      end

      it('reads the template') { expect { made }.to raise_error(error) }
    end

    context 'when the dir is checked' do
      let(:branch_lines) { ['pr/branch is moon, use wip'] }
      let(:answer) { ['pr/branch is moon, use wip'] }
      let(:checked) { Pr::Run.check('/moon', '/home') }

      before do
        stub(Pr::Git).new('/moon') { git }
        stub(Config::Layers::Values).new('/moon', '/home') { config }
        stub(Pr::Rules).new { rules }
      end

      it('gives the lines of the dir') { expect(checked).to eq(answer) }
    end
  end
end
