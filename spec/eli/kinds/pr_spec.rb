module Eli
  module Kinds
    RSpec.describe Pr do
      let(:error) { Output::Error }
      subject(:lines) { described_class.new(git, config, rules).lines }

      let(:git) { Object.new }
      let(:config) { Object.new }
      let(:rules) { :rules }
      let(:refs) { Object.new }
      let(:branch) { Object.new }
      let(:strays) { Object.new }
      let(:wip) { Object.new }
      let(:done) { Object.new }
      let(:empty) { Object.new }
      let(:wip_diff) { Object.new }
      let(:done_diff) { empty }
      let(:repo) { true }
      let(:main) { true }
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
        stub(git).repo? { repo }
        stub(git).numstat(base, 'heads/wip') { wip_numstat }
        stub(git).numstat(base, done_tip) { done_text }
        stub(config).branches { branches }
        stub(described_class::Refs).new(git) { refs }
        stub(refs).names { names }
        stub(refs).main? { main }
        stub(refs).base { base }
        stub(refs).tip('wip') { 'heads/wip' }
        stub(refs).tip('done') { done_tip }
        stub(described_class::Branch).new(git) { branch }
        stub(branch).lines { branch_lines }
        stub(described_class::Strays).new(names, extra, rules) { strays }
        stub(strays).lines { stray_lines }
        stub(described_class::Diff).new('') { empty }
        stub(described_class::Diff).new(wip_text) { wip_diff }
        stub(described_class::Diff).new(done_text) { done_diff }
        stub(described_class::Wip).new(names, wip_diff, rules) { wip }
        stub(wip).lines { wip_lines }
        stub(described_class::Done).new(names, done_diff, rules) { done }
        stub(done).lines { done_lines }
      end

      context 'when the dir is not a git repo' do
        let(:repo) { false }
        let(:answer) { ['pr/repo is not a git repo'] }

        it('says the dir is not a git repo') { expect(lines).to eq(answer) }
      end

      context 'when main is missing' do
        let(:main) { false }
        let(:branch_lines) { ['pr/branch is moon, use wip'] }
        let(:answer) { ['pr/main is missing'] }

        it('says main is missing') { expect(lines).to eq(answer) }
        it('checks no branch') { expect(lines).to eq(answer) }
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
        let(:branch_lines) { ['b'] }
        let(:stray_lines) { ['s'] }
        let(:done_lines) { ['d'] }
        let(:answer) { %w[b s d] }

        it('gives them in that order') { expect(lines).to eq(answer) }
      end

      context 'with done in the names' do
        let(:names) { %w[main wip done] }
        let(:done_lines) { ['pr/size done has 101 files, max is 100'] }
        let(:answer) { ['pr/size done has 101 files, max is 100'] }

        it('gives the done lines') { expect(lines).to eq(answer) }
      end

      context 'with wip' do
        let(:wip_lines) { ['pr/size wip has 101 files and no done'] }
        let(:answer) { ['pr/size wip has 101 files and no done'] }

        it('gives the wip lines') { expect(lines).to eq(answer) }
      end

      context 'when wip is not there' do
        let(:names) { %w[main moon] }
        let(:wip_diff) { empty }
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
          stub(Schema::Template).new('pr', described_class::Rules) do
            raise error
          end
        end

        it('reads the template') { expect { made }.to raise_error(error) }
      end

      context 'when the dir is checked' do
        let(:branch_lines) { ['pr/branch is moon, use wip'] }
        let(:answer) { ['pr/branch is moon, use wip'] }
        let(:checked) { Pr.check('/moon', '/home') }

        before do
          stub(described_class::Git).new('/moon') { git }
          stub(Settings::Config).new('/moon', '/home') { config }
          stub(described_class::Rules).new { rules }
        end

        it('gives the lines of the dir') { expect(checked).to eq(answer) }
      end
    end
  end
end
