RSpec.describe Eli::Git do
  around do |example|
    Dir.mktmpdir { |tmp| Dir.chdir(File.realpath(tmp)) { example.run } }
  end

  let(:c_locale) { { 'LC_ALL' => 'C' } }

  def dir = Dir.pwd

  def git_for(path = '/moon') = described_class.new(path)

  def status(success) = instance_double(Process::Status, success?: success)

  def stub_git(words, out = '', err = '', st = nil)
    allow(Open3).to receive(:capture3)
      .with(c_locale, 'git', '-C', '/moon', *words)
      .and_return([out, err, st])
  end

  def inside(out, err, success)
    stub_git(%w[rev-parse --is-inside-work-tree], out, err, status(success))
  end

  def rev_parse(success)
    words = %w[rev-parse --verify --quiet refs/remotes/origin/main]
    stub_git(words, '', '', status(success))
  end

  def git(*words)
    args = ['git', '-C', dir, *words]
    system(*args, out: File::NULL, err: File::NULL, exception: true)
  end

  def repo(*words)
    git('init', '-q', *words)
    git('config', 'user.name', 'eli')
    git('config', 'user.email', 'eli@example.com')
  end

  def commit(msg) = git('commit', '-q', '--allow-empty', '-m', msg)

  def orphan(name)
    git('checkout', '-q', '--orphan', name)
    commit(name)
  end

  def commit_file(name, text, msg)
    File.write("#{dir}/#{name}", text)
    git('add', name)
    git('commit', '-q', '-m', msg)
  end

  def with_env(pairs)
    kept = pairs.to_h { |key, _| [key, ENV.fetch(key, nil)] }
    pairs.each { |key, value| ENV[key] = value }
    yield
  ensure
    kept.each { |key, value| ENV[key] = value }
  end

  def dubious_env
    {
      'GIT_TEST_ASSUME_DIFFERENT_OWNER' => '1',
      'GIT_CONFIG_GLOBAL' => File::NULL,
      'GIT_CONFIG_SYSTEM' => File::NULL
    }
  end

  def tagged(name)
    commit('old')
    git('tag', name)
  end

  def grow(branch, file, text)
    git('checkout', '-q', '-B', branch)
    commit_file(file, text, file)
  end

  def sized(branch)
    found = git_for(dir)
    refs = Eli::Pr::Refs.new(found)
    [found.heads, found.numstat(refs.base, refs.tip(branch))]
  end

  it 'asks git in the C locale so its messages stay in English' do
    stub_git(%w[branch --show-current], "wip\n")

    expect(git_for.branch).to eq('wip')
  end

  it 'gives the current branch' do
    stub_git(%w[branch --show-current], "wip\n")

    expect(git_for.branch).to eq('wip')
  end

  it 'gives a branch name with an accent as UTF-8' do
    stub_git(%w[branch --show-current], "caf\u00e9\n".b)

    expect(git_for.branch).to eq('café')
  end

  it 'gives an empty name on a detached HEAD' do
    stub_git(%w[branch --show-current], "\n")

    expect(git_for.branch).to eq('')
  end

  it 'gives the local branch names' do
    words = ['for-each-ref', 'refs/heads', '--format=%(refname:lstrip=2)']
    stub_git(words, "main\nwip\n")

    expect(git_for.heads).to eq(%w[main wip])
  end

  it 'has a remote ref when rev-parse exits 0' do
    rev_parse(true)

    expect(git_for.ref?('main')).to be(true)
  end

  it 'has no remote ref when rev-parse exits 1' do
    rev_parse(false)

    expect(git_for.ref?('main')).to be(false)
  end

  it 'is not a repo when git says false in a .git folder or a bare repo' do
    stub_git(%w[rev-parse --is-inside-work-tree], "false\n", '', status(true))

    expect(git_for.repo?).to be(false)
  end

  it 'is not a repo when git says it is not a git repository' do
    msg = "fatal: not a git repository (or any of the parent dirs): .git\n"
    inside('', msg, false)

    expect(git_for.repo?).to be(false)
  end

  it 'raises the git reason when git refuses the repo' do
    git('init', '-q')
    with_env(dubious_env) do
      expect { git_for(dir).repo? }
        .to raise_error(Eli::Error, /\Agit: detected dubious ownership/)
    end
  end

  it 'takes the fatal line when git prints a warning first' do
    inside('', "warning: moon\nfatal: detected dubious ownership\n", false)

    expect { git_for.repo? }
      .to raise_error(Eli::Error, 'git: detected dubious ownership')
  end

  it 'takes the first line when git has no fatal line' do
    inside('', "warning: moon\n", false)

    expect { git_for.repo? }
      .to raise_error(Eli::Error, 'git: warning: moon')
  end

  it 'says git is not installed when a call finds no git' do
    allow(Open3).to receive(:capture3).and_raise(Errno::ENOENT)

    expect { git_for.repo? }.to raise_error(Eli::Error, 'git is not installed')
  end

  it 'says git is not installed when a probe finds no git' do
    allow(Open3).to receive(:capture3).and_raise(Errno::ENOENT)

    expect { git_for.ref?('main') }
      .to raise_error(Eli::Error, 'git is not installed')
  end

  it 'says git is not installed when the PATH holds no git' do
    with_env('PATH' => '/moon/bin') do
      expect { git_for.repo? }
        .to raise_error(Eli::Error, 'git is not installed')
    end
  end

  it 'gives the numstat from base to tip' do
    words = ['diff', '--numstat', 'origin/main...wip']
    stub_git(words, "3\t0\tmoon.md\n", '', status(true))

    expect(git_for.numstat('origin/main', 'wip')).to eq("3\t0\tmoon.md\n")
  end

  it 'raises git first line when a diff has no merge base' do
    repo('-b', 'main')
    commit('main')
    orphan('wip')

    expect { git_for(dir).numstat('main', 'wip') }
      .to raise_error(Eli::Error, 'git diff: main...wip: no merge base')
  end

  it 'compares the branch main and not a tag main' do
    repo('-b', 'main')
    tagged('main')
    grow('main', 'b.md', "two\n")
    grow('wip', 'a.md', "one\n")

    expect(sized('wip')).to eq([%w[main wip], "1\t0\ta.md\n"])
  end
end
