RSpec.describe Eli::Git do
  let(:c_locale) { { 'LC_ALL' => 'C' } }

  it 'asks git in the C locale so its messages stay in English' do
    allow(Open3).to receive(:capture3)
      .with(c_locale, 'git', '-C', '/moon', 'branch', '--show-current')
      .and_return(["wip\n", '', nil])

    expect(described_class.new('/moon').branch).to eq('wip')
  end

  it 'gives the current branch' do
    allow(Open3).to receive(:capture3)
      .with(c_locale, 'git', '-C', '/moon', 'branch', '--show-current')
      .and_return(["wip\n", '', nil])

    expect(described_class.new('/moon').branch).to eq('wip')
  end

  it 'gives a branch name with an accent as UTF-8' do
    allow(Open3).to receive(:capture3)
      .with(c_locale, 'git', '-C', '/moon', 'branch', '--show-current')
      .and_return(["caf\u00e9\n".b, '', nil])

    expect(described_class.new('/moon').branch).to eq('café')
  end

  it 'gives an empty name on a detached HEAD' do
    allow(Open3).to receive(:capture3)
      .with(c_locale, 'git', '-C', '/moon', 'branch', '--show-current')
      .and_return(["\n", '', nil])

    expect(described_class.new('/moon').branch).to eq('')
  end

  it 'gives the local branch names' do
    allow(Open3).to receive(:capture3)
      .with(c_locale, 'git', '-C', '/moon', 'for-each-ref', 'refs/heads',
        '--format=%(refname:lstrip=2)'
      )
      .and_return(["main\nwip\n", '', nil])

    expect(described_class.new('/moon').heads).to eq(%w[main wip])
  end

  def rev_parse(success)
    allow(Open3).to receive(:capture3)
      .with(c_locale, 'git', '-C', '/moon', 'rev-parse', '--verify', '--quiet',
        'refs/remotes/origin/main'
      )
      .and_return(['', '', instance_double(Process::Status, success?: success)])
  end

  it 'has a remote ref when rev-parse exits 0' do
    rev_parse(true)

    expect(described_class.new('/moon').ref?('main')).to be(true)
  end

  it 'has no remote ref when rev-parse exits 1' do
    rev_parse(false)

    expect(described_class.new('/moon').ref?('main')).to be(false)
  end

  it 'is not a repo when git says false in a .git folder or a bare repo' do
    allow(Open3).to receive(:capture3)
      .with(c_locale, 'git', '-C', '/moon',
        'rev-parse', '--is-inside-work-tree'
      )
      .and_return(
        ["false\n", '', instance_double(Process::Status, success?: true)]
      )

    expect(described_class.new('/moon').repo?).to be(false)
  end

  def inside(out, err, success)
    allow(Open3).to receive(:capture3)
      .with(c_locale, 'git', '-C', '/moon',
        'rev-parse', '--is-inside-work-tree'
      )
      .and_return(
        [out, err, instance_double(Process::Status, success?: success)]
      )
  end

  it 'is not a repo when git says it is not a git repository' do
    msg = "fatal: not a git repository (or any of the parent dirs): .git\n"
    inside('', msg, false)

    expect(described_class.new('/moon').repo?).to be(false)
  end

  it 'raises the git reason when git refuses the repo' do
    keys = %w[
      GIT_TEST_ASSUME_DIFFERENT_OWNER GIT_CONFIG_GLOBAL GIT_CONFIG_SYSTEM
    ]
    kept = keys.to_h { |key| [key, ENV.fetch(key, nil)] }
    Dir.mktmpdir do |dir|
      git_in(dir, 'init', '-q')
      ENV['GIT_TEST_ASSUME_DIFFERENT_OWNER'] = '1'
      ENV['GIT_CONFIG_GLOBAL'] = File::NULL
      ENV['GIT_CONFIG_SYSTEM'] = File::NULL

      expect { described_class.new(dir).repo? }
        .to raise_error(Eli::Error, /\Agit: detected dubious ownership/)
    end
  ensure
    kept.each { |key, value| ENV[key] = value }
  end

  it 'takes the fatal line when git prints a warning first' do
    inside('', "warning: moon\nfatal: detected dubious ownership\n", false)

    expect { described_class.new('/moon').repo? }
      .to raise_error(Eli::Error, 'git: detected dubious ownership')
  end

  it 'takes the first line when git has no fatal line' do
    inside('', "warning: moon\n", false)

    expect { described_class.new('/moon').repo? }
      .to raise_error(Eli::Error, 'git: warning: moon')
  end

  it 'says git is not installed when a call finds no git' do
    allow(Open3).to receive(:capture3).and_raise(Errno::ENOENT)

    expect { described_class.new('/moon').repo? }
      .to raise_error(Eli::Error, 'git is not installed')
  end

  it 'says git is not installed when a probe finds no git' do
    allow(Open3).to receive(:capture3).and_raise(Errno::ENOENT)

    expect { described_class.new('/moon').ref?('main') }
      .to raise_error(Eli::Error, 'git is not installed')
  end

  it 'says git is not installed when the PATH holds no git' do
    path = ENV.fetch('PATH')
    ENV['PATH'] = '/moon/bin'

    expect { described_class.new('/moon').repo? }
      .to raise_error(Eli::Error, 'git is not installed')
  ensure
    ENV['PATH'] = path
  end

  it 'gives the numstat from base to tip' do
    status = instance_double(Process::Status, success?: true)
    allow(Open3).to receive(:capture3)
      .with(c_locale, 'git', '-C', '/moon', 'diff', '--numstat',
        'origin/main...wip'
      )
      .and_return(["3\t0\tmoon.md\n", '', status])

    expect(described_class.new('/moon').numstat('origin/main', 'wip'))
      .to eq("3\t0\tmoon.md\n")
  end

  def git_in(dir, *args)
    ident = %w[-c user.name=eli -c user.email=eli@example.com]
    cmd = ['git', '-C', dir, *ident, *args]
    system(*cmd, out: File::NULL, err: File::NULL, exception: true)
  end

  it 'raises git first line when a diff has no merge base' do
    Dir.mktmpdir do |dir|
      git_in(dir, 'init', '-q', '-b', 'main')
      git_in(dir, 'commit', '-q', '--allow-empty', '-m', 'main')
      git_in(dir, 'checkout', '-q', '--orphan', 'wip')
      git_in(dir, 'commit', '-q', '--allow-empty', '-m', 'wip')

      expect { described_class.new(dir).numstat('main', 'wip') }
        .to raise_error(Eli::Error, 'git diff: main...wip: no merge base')
    end
  end

  it 'compares the branch main and not a tag main' do
    Dir.mktmpdir do |dir|
      git_in(dir, 'init', '-q', '-b', 'main')
      git_in(dir, 'commit', '-q', '--allow-empty', '-m', 'old')
      git_in(dir, 'tag', 'main')
      File.write(File.join(dir, 'b.md'), "two\n")
      git_in(dir, 'add', 'b.md')
      git_in(dir, 'commit', '-q', '-m', 'new')
      git_in(dir, 'checkout', '-q', '-b', 'wip')
      File.write(File.join(dir, 'a.md'), "one\n")
      git_in(dir, 'add', 'a.md')
      git_in(dir, 'commit', '-q', '-m', 'wip')
      git = described_class.new(dir)
      refs = Eli::Pr::Refs.new(git)

      expect(git.heads).to eq(%w[main wip])
      expect(git.numstat(refs.base, refs.tip('wip'))).to eq("1\t0\ta.md\n")
    end
  end
end
