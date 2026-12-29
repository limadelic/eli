module Eli
  module Kinds
    RSpec.describe Pr::Git do
      let(:error) { Output::Error }
      subject(:git) { described_class.new('/moon') }

      let(:env) { { 'LC_ALL' => 'C' } }
      let(:base) { ['git', '-C', '/moon'] }
      let(:status) { Object.new }
      let(:text) { '' }
      let(:err) { '' }
      let(:ok) { true }
      let(:reply) { [text, err, status] }

      before do
        stub(status).success? { ok }
        stub(Open3).capture3(env, *base, *words) { reply }
      end

      describe '#branch' do
        let(:words) { ['branch', '--show-current'] }

        {
          'a plain branch name' => ["wip\n", 'wip'],
          'an accent in the name' => ["caf\u00e9\n".b, 'café'],
          'a detached HEAD' => ["\n", '']
        }.each do |name, (out, want)|
          context name do
            let(:text) { out }

            it { expect(git.branch).to eq(want) }
          end
        end
      end

      describe '#heads' do
        let(:words) do
          ['for-each-ref', 'refs/heads', '--format=%(refname:lstrip=2)']
        end

        let(:text) { "main\nwip\n" }

        it 'gives the local branch names' do
          expect(git.heads).to eq(%w[main wip])
        end
      end

      describe '#ref?' do
        let(:words) do
          ['rev-parse', '--verify', '--quiet', 'refs/remotes/origin/main']
        end

        subject(:ref) { git.ref?('main') }

        {
          'a remote ref' => true,
          'no remote ref' => false
        }.each do |name, found|
          context name do
            let(:ok) { found }

            it { expect(ref).to be(found) }
          end
        end

        context 'with no git' do
          let(:reply) { raise Errno::ENOENT }

          it { expect { ref }.to raise_error(error, 'git is not installed') }
        end
      end

      describe '#repo?' do
        let(:words) { ['rev-parse', '--is-inside-work-tree'] }

        subject(:repo) { git.repo? }

        outside = 'fatal: not a git repository ' \
                  "(or any of the parent dirs): .git\n"

        {
          'a work tree' => ["true\n", '', true, true],
          'a .git folder or a bare repo' => ["false\n", '', true, false],
          'outside a repo' => ['', outside, false, false]
        }.each do |name, (out, msg, found, want)|
          context name do
            let(:text) { out }
            let(:err) { msg }
            let(:ok) { found }

            it { expect(repo).to be(want) }
          end
        end

        context 'with a git error' do
          let(:ok) { false }

          dubious = 'git: detected dubious ownership'
          cafe = "cannot change to '/moon/caf\u00e9': No such file or directory"
          path = '/moon/not a git repository/x'
          gone = "cannot change to '#{path}': No such file or directory"

          {
            'a git reason' => ["fatal: detected dubious ownership\n", dubious],
            'a warning before the fatal line' =>
              ["warning: moon\nfatal: detected dubious ownership\n", dubious],
            'two fatal lines' => ["fatal: moon\nfatal: sol\n", 'git: moon'],
            'no fatal line' => ["warning: moon\n", 'git: warning: moon'],
            'no output at all' => ['', 'git: '],
            'a path with an accent' => ["fatal: #{cafe}\n".b, "git: #{cafe}"],
            'a folder that is not there' => ["fatal: #{gone}\n", "git: #{gone}"]
          }.each do |name, (msg, want)|
            context name do
              let(:err) { msg }

              it { expect { repo }.to raise_error(error, want) }
            end
          end
        end
      end

      describe '#numstat' do
        let(:from) { 'origin/main' }
        let(:words) { ['diff', '--numstat', "#{from}...wip"] }

        subject(:diff) { git.numstat(from, 'wip') }

        context 'with a merge base' do
          let(:text) { "3\t0\tmoon.md\n" }

          it { expect(diff).to eq("3\t0\tmoon.md\n") }
        end

        context 'with an accent in a path' do
          let(:text) { "0\t0\tcaf\u00e9.md\n".b }

          it { expect(diff).to eq("0\t0\tcaf\u00e9.md\n") }
        end

        context 'with no merge base' do
          let(:from) { 'main' }
          let(:ok) { false }
          let(:err) { "fatal: main...wip: no merge base\n" }
          let(:want) { 'git diff: main...wip: no merge base' }

          it { expect { diff }.to raise_error(error, want) }
        end
      end
    end
  end
end
