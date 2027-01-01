module Eli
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
        let(:missing) { ['', '', Output::Command::Missing.new('git')] }
        before { stub(Output::Command).run([*base, *words], env) { missing } }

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

    describe '#shallow?' do
      let(:words) { ['rev-parse', '--is-shallow-repository'] }

      {
        'a shallow clone' => ["true\n", true],
        'a full clone' => ["false\n", false]
      }.each do |name, (out, want)|
        context name do
          let(:text) { out }

          it { expect(git.shallow?).to be(want) }
        end
      end
    end

    describe '#numstat' do
      let(:from) { 'origin/main' }
      let(:words) { ['diff', '--numstat', '-M', "#{from}...wip"] }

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

    describe '#status' do
      let(:words) do
        ['diff', '--name-status', '-z', '-M50%', 'origin/main...wip']
      end

      subject(:rows) { git.status('origin/main', 'wip', 50) }

      context 'with a delete, an add and a rename' do
        let(:text) { "D\0old.rb\0A\0new.rb\0R087\0old.rb\0new.rb\0" }
        let(:want) { [%w[D old.rb], %w[A new.rb], %w[R087 old.rb new.rb]] }

        it { expect(rows).to eq(want) }
      end

      context 'with a tab, a space and an accent in a path' do
        let(:text) { "A\0a\tb c.rb\0M\0caf\u00e9.md\0".b }
        let(:want) { [['A', "a\tb c.rb"], ['M', "caf\u00e9.md"]] }

        it { expect(rows).to eq(want) }
      end

      context 'with no change' do
        it { expect(rows).to eq([]) }
      end

      context 'with no merge base' do
        let(:ok) { false }
        let(:err) { "fatal: bad revision 'origin/main...wip'\n" }
        let(:want) { "git diff: bad revision 'origin/main...wip'" }

        it { expect { rows }.to raise_error(error, want) }
      end
    end

    describe '#merged?' do
      let(:words) do
        ['merge-tree', '--write-tree', 'origin/main', 'heads/done']
      end
      let(:main_tree) { "same\n" }

      subject(:merged) { git.merged?('origin/main', 'heads/done') }

      before do
        stub(Open3).capture3(env, *base, 'rev-parse', 'origin/main^{tree}') do
          [main_tree, '', status]
        end
      end

      context 'with a merge that gives the main tree' do
        let(:text) { "same\n" }

        it { expect(merged).to be(true) }
      end

      context 'with a merge that gives another tree' do
        let(:text) { "other\n" }

        it { expect(merged).to be(false) }
      end

      context 'with a conflict' do
        let(:ok) { false }
        let(:text) { "same\n" }

        it { expect(merged).to be(false) }
      end

      context 'with a git too old for merge-tree' do
        let(:ok) { false }

        it { expect(merged).to be(false) }
      end
    end

    describe '#base' do
      let(:words) { ['merge-base', 'origin/main', 'wip'] }

      subject(:sha) { git.base('origin/main', 'wip') }

      context 'with a merge base' do
        let(:text) { "abc123\n" }

        it { expect(sha).to eq('abc123') }
      end

      context 'with no merge base' do
        let(:ok) { false }
        let(:err) { "fatal: Not a valid object name main\n" }
        let(:want) { 'git merge-base: Not a valid object name main' }

        it { expect { sha }.to raise_error(error, want) }
      end
    end

    describe '#tracked' do
      let(:words) { ['ls-files', '-z'] }
      let(:text) { "a.md\0lib/b.rb\0" }

      it 'gives the tracked paths' do
        expect(git.tracked).to eq(%w[a.md lib/b.rb])
      end
    end

    describe '#show' do
      let(:words) { ['show', 'wip:moon.md'] }

      subject(:content) { git.show('wip', 'moon.md') }

      context 'with text' do
        let(:text) { "moon\n" }

        it { expect(content).to eq("moon\n") }
      end

      context 'with a file that is not UTF-8' do
        let(:text) { "caf\xE9\n".b }

        it { expect(content).to eq("caf\uFFFD\n") }
      end

      context 'with no such file' do
        let(:ok) { false }
        let(:err) { "fatal: path 'moon.md' does not exist in 'wip'\n" }
        let(:want) { "git show: path 'moon.md' does not exist in 'wip'" }

        it { expect { content }.to raise_error(error, want) }
      end
    end
  end
end
