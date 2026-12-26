require 'tmpdir'

RSpec.describe Eli::Pr do
  around do |example|
    Dir.mktmpdir { |tmp| Dir.chdir(File.realpath(tmp)) { example.run } }
  end

  def dir = Dir.pwd

  let(:config) { instance_double(Eli::Settings::Config, branches: []) }

  def put(path, text) = File.write(path, text)

  def files(count) = "1\t0\ta.md\n" * count

  def git_with(**words) = instance_double(Eli::Git, **words)

  def lines_for(git, conf = config) = described_class.new(git, conf).lines

  def lines_of(conf = config, **words) = lines_for(git_with(**words), conf)

  def on(branch, heads, **more)
    git_with(repo?: true, branch:, heads:, ref?: false, **more)
  end

  def off(name) = "pr/branch is #{name}, use wip"

  def stray(names, known = 'main, wip or done')
    "pr/branches #{names} is not #{known}"
  end

  def allowing(*branches) = instance_double(Eli::Settings::Config, branches:)

  def built(type, path, made)
    allow(type).to receive(:new).with(path).and_return(made)
  end

  def known(git, *names)
    names.each do |name|
      allow(git).to receive(:ref?).with(name).and_return(true)
    end
  end

  def sizes(git, base, counts)
    counts.each do |tip, count|
      allow(git).to receive(:numstat).with(base, tip).and_return(files(count))
    end
  end

  it 'says the dir is not a git repo' do
    expect(lines_of(repo?: false)).to eq(['pr/repo is not a git repo'])
  end

  it 'says main is missing with no main and no branch line' do
    expect(lines_of(repo?: true, heads: %w[moon], ref?: false))
      .to eq(['pr/main is missing'])
  end

  it 'is clean in a git repo on wip' do
    git = on('wip', %w[main wip], numstat: '')
    expect(lines_for(git)).to eq([])
  end

  it 'makes no diff of a branch that is not there' do
    git = on('moon', %w[main moon])
    expect(lines_for(git)).to eq([off('moon'), stray('moon')])
  end

  it 'gives the branch line in a git repo off wip' do
    git = on('moon', %w[main moon], numstat: '')
    expect(lines_for(git)).to eq([off('moon'), stray('moon')])
  end

  it 'gives the stray line alone on wip' do
    git = on('wip', %w[main wip moon], numstat: '')
    expect(lines_for(git)).to eq([stray('moon')])
  end

  it 'gives the branch line before the stray line' do
    git = on('moon', %w[main moon sol], numstat: '')
    expect(lines_for(git)).to eq([off('moon'), stray('moon, sol')])
  end

  it 'allows the branches named in the config' do
    git = on('wip', %w[main wip mars], numstat: '')
    expect(lines_for(git, allowing('mars'))).to eq([])
  end

  it 'lists the config branches in the stray line' do
    git = on('wip', %w[main wip moon], numstat: '')
    expect(lines_for(git, allowing('mars')))
      .to eq([stray('moon', 'main, wip, done or mars')])
  end

  it 'gives the size line after the branch and stray lines' do
    git = on('moon', %w[main moon wip], numstat: files(101))
    want = [off('moon'), stray('moon'), 'pr/size wip has 101 files and no done']
    expect(lines_for(git)).to eq(want)
  end

  it 'stops on an invalid config before any git check' do
    bad = instance_double(Eli::Settings::Config)
    allow(bad).to receive(:branches).and_raise(Eli::Error, 'bad')
    expect { lines_of(bad) }.to raise_error(Eli::Error, 'bad')
  end

  it 'sizes origin done and not the local done' do
    git = on('wip', %w[main wip done])
    known(git, 'main', 'done')
    sizes(git, 'origin/main', 'heads/wip' => 0, 'origin/done' => 51)
    sizes(git, 'origin/main', 'done' => 3)
    expect(lines_for(git)).to eq([])
  end

  it 'is clean with a wip over the max when origin has a done' do
    git = on('wip', %w[main wip])
    known(git, 'done')
    sizes(git, 'heads/main', 'heads/wip' => 101, 'origin/done' => 51)
    expect(lines_for(git)).to eq([])
  end

  it 'sizes wip against origin main and not the stale local main' do
    git = on('wip', %w[main wip])
    known(git, 'main')
    sizes(git, 'origin/main', 'heads/wip' => 60, 'done' => 0)
    expect(lines_for(git)).to eq([])
  end

  it 'checks a dir through Git and Config' do
    git = git_with(repo?: false)
    built(Eli::Git, '/moon', git)
    built(Eli::Settings::Config, '/moon', config)
    expect(described_class.check('/moon'))
      .to eq(['pr/repo is not a git repo'])
  end

  it 'reads the pr template before any git check' do
    put('pr.yml', "branches: main\n")
    stub_const('Eli::Template::DIR', dir)
    expect { described_class.new(git_with, config) }
      .to raise_error(Eli::Error, 'pr.yml branches: wants a list')
  end

  {
    "sections: off\n" => '.eli.yml sections: invalid value "off"',
    "sections: [\n" => '.eli.yml does not parse',
    "- sol\n" => '.eli.yml is not a map',
    "patterns:\n  solo:\n    local: CLAUDE.local.md\n" =>
      '.eli.yml patterns: solo.local must have {name} one time'
  }.each do |text, fault|
    it "names #{fault} and halts" do
      put('.eli.yml', text)
      expect { Eli::Settings::Stack.new(dir).check }
        .to raise_error(Eli::Error, fault)
    end
  end
end
