RSpec.describe Eli::Git do
  subject(:git) { described_class.new('/moon') }

  let(:env) { { 'LC_ALL' => 'C' } }
  let(:base) { ['git', '-C', '/moon'] }
  let(:status) { Object.new }

  describe '#branch' do
    context 'with a branch' do
      before do
        stub(Open3).capture3(env, *base, 'branch', '--show-current') do
          ["wip\n", '', status]
        end
      end

      it 'gives the name git prints in the C locale' do
        expect(git.branch).to eq('wip')
      end
    end

    context 'with an accent' do
      before do
        stub(Open3).capture3(env, *base, 'branch', '--show-current') do
          ["caf\u00e9\n".b, '', status]
        end
      end

      it 'gives the name as UTF-8' do
        expect(git.branch).to eq('café')
      end
    end

    context 'on a detached HEAD' do
      before do
        stub(Open3).capture3(env, *base, 'branch', '--show-current') do
          ["\n", '', status]
        end
      end

      it 'gives an empty name' do
        expect(git.branch).to eq('')
      end
    end
  end

  describe '#heads' do
    let(:words) do
      ['for-each-ref', 'refs/heads', '--format=%(refname:lstrip=2)']
    end

    before do
      stub(Open3).capture3(env, *base, *words) { ["main\nwip\n", '', status] }
    end

    it 'gives the local branch names' do
      expect(git.heads).to eq(%w[main wip])
    end
  end

  describe '#ref?' do
    let(:words) do
      ['rev-parse', '--verify', '--quiet', 'refs/remotes/origin/main']
    end

    context 'with a remote ref' do
      before do
        stub(status).success? { true }
        stub(Open3).capture3(env, *base, *words) { ['', '', status] }
      end

      it 'has the remote ref' do
        expect(git.ref?('main')).to be(true)
      end
    end

    context 'without a remote ref' do
      before do
        stub(status).success? { false }
        stub(Open3).capture3(env, *base, *words) { ['', '', status] }
      end

      it 'has no remote ref' do
        expect(git.ref?('main')).to be(false)
      end
    end

    context 'with no git' do
      before do
        stub(Open3).capture3(env, *base, *words) { raise Errno::ENOENT }
      end

      it 'says git is not installed' do
        expect { git.ref?('main') }
          .to raise_error(Eli::Error, 'git is not installed')
      end
    end
  end

  describe '#repo?' do
    let(:words) { ['rev-parse', '--is-inside-work-tree'] }

    context 'in a work tree' do
      before do
        stub(status).success? { true }
        stub(Open3).capture3(env, *base, *words) { ["true\n", '', status] }
      end

      it 'is a repo' do
        expect(git.repo?).to be(true)
      end
    end

    context 'in a .git folder or a bare repo' do
      before do
        stub(status).success? { true }
        stub(Open3).capture3(env, *base, *words) { ["false\n", '', status] }
      end

      it 'is not a repo' do
        expect(git.repo?).to be(false)
      end
    end

    context 'outside a repo' do
      let(:err) do
        "fatal: not a git repository (or any of the parent dirs): .git\n"
      end

      before do
        stub(status).success? { false }
        stub(Open3).capture3(env, *base, *words) { ['', err, status] }
      end

      it 'is not a repo' do
        expect(git.repo?).to be(false)
      end
    end

    context 'with a git reason' do
      before do
        stub(status).success? { false }
        stub(Open3).capture3(env, *base, *words) do
          ['', "fatal: detected dubious ownership\n", status]
        end
      end

      it 'raises the git reason' do
        expect { git.repo? }
          .to raise_error(Eli::Error, 'git: detected dubious ownership')
      end
    end

    context 'with a warning before the fatal line' do
      before do
        stub(status).success? { false }
        stub(Open3).capture3(env, *base, *words) do
          ['', "warning: moon\nfatal: detected dubious ownership\n", status]
        end
      end

      it 'raises the fatal line' do
        expect { git.repo? }
          .to raise_error(Eli::Error, 'git: detected dubious ownership')
      end
    end

    context 'with two fatal lines' do
      before do
        stub(status).success? { false }
        stub(Open3).capture3(env, *base, *words) do
          ['', "fatal: moon\nfatal: sol\n", status]
        end
      end

      it 'raises the first fatal line' do
        expect { git.repo? }.to raise_error(Eli::Error, 'git: moon')
      end
    end

    context 'with no fatal line' do
      before do
        stub(status).success? { false }
        stub(Open3).capture3(env, *base, *words) do
          ['', "warning: moon\n", status]
        end
      end

      it 'raises the first line' do
        expect { git.repo? }.to raise_error(Eli::Error, 'git: warning: moon')
      end
    end

    context 'with no git' do
      before do
        stub(Open3).capture3(env, *base, *words) { raise Errno::ENOENT }
      end

      it 'says git is not installed' do
        expect { git.repo? }
          .to raise_error(Eli::Error, 'git is not installed')
      end
    end
  end

  describe '#numstat' do
    context 'with a merge base' do
      let(:words) { ['diff', '--numstat', 'origin/main...wip'] }

      before do
        stub(status).success? { true }
        stub(Open3).capture3(env, *base, *words) do
          ["3\t0\tmoon.md\n", '', status]
        end
      end

      it 'gives the numstat from base to tip' do
        expect(git.numstat('origin/main', 'wip')).to eq("3\t0\tmoon.md\n")
      end
    end

    context 'with no merge base' do
      let(:words) { ['diff', '--numstat', 'main...wip'] }

      before do
        stub(status).success? { false }
        stub(Open3).capture3(env, *base, *words) do
          ['', "fatal: main...wip: no merge base\n", status]
        end
      end

      it 'raises the git first line' do
        expect { git.numstat('main', 'wip') }
          .to raise_error(Eli::Error, 'git diff: main...wip: no merge base')
      end
    end
  end
end
