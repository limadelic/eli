require 'tmpdir'

RSpec.describe Eli::Pr do
  let(:config) { instance_double(Eli::Settings::Config, branches: []) }

  it 'says the dir is not a git repo' do
    git = instance_double(Eli::Git, repo?: false)

    expect(described_class.new(git, config).lines)
      .to eq(['pr/repo is not a git repo'])
  end

  it 'says main is missing with no main and no branch line' do
    git = instance_double(Eli::Git, repo?: true, heads: %w[moon], ref?: false)

    expect(described_class.new(git, config).lines).to eq(['pr/main is missing'])
  end

  it 'is clean in a git repo on wip' do
    git = instance_double(
      Eli::Git, repo?: true, branch: 'wip',
      heads: %w[main wip], ref?: false, numstat: ''
    )

    expect(described_class.new(git, config).lines).to eq([])
  end

  it 'makes no diff of a branch that is not there' do
    git = instance_double(
      Eli::Git, repo?: true, branch: 'moon',
      heads: %w[main moon], ref?: false
    )

    expect(described_class.new(git, config).lines)
      .to eq(
        [
          'pr/branch is moon, use wip',
          'pr/branches moon is not main, wip or done'
        ]
      )
  end

  it 'gives the branch line in a git repo off wip' do
    git = instance_double(
      Eli::Git, repo?: true, branch: 'moon',
      heads: %w[main moon], ref?: false, numstat: ''
    )

    expect(described_class.new(git, config).lines)
      .to eq(
        [
          'pr/branch is moon, use wip',
          'pr/branches moon is not main, wip or done'
        ]
      )
  end

  it 'gives the stray line alone on wip' do
    git = instance_double(
      Eli::Git, repo?: true, branch: 'wip',
      heads: %w[main wip moon], ref?: false, numstat: ''
    )

    expect(described_class.new(git, config).lines)
      .to eq(['pr/branches moon is not main, wip or done'])
  end

  it 'gives the branch line before the stray line' do
    git = instance_double(
      Eli::Git, repo?: true, branch: 'moon',
      heads: %w[main moon sol], ref?: false, numstat: ''
    )

    expect(described_class.new(git, config).lines)
      .to eq(
        [
          'pr/branch is moon, use wip',
          'pr/branches moon, sol is not main, wip or done'
        ]
      )
  end

  it 'allows the branches named in the config' do
    git = instance_double(
      Eli::Git, repo?: true, branch: 'wip',
      heads: %w[main wip mars], ref?: false, numstat: ''
    )
    config = instance_double(Eli::Settings::Config, branches: %w[mars])

    expect(described_class.new(git, config).lines).to eq([])
  end

  it 'lists the config branches in the stray line' do
    git = instance_double(
      Eli::Git, repo?: true, branch: 'wip',
      heads: %w[main wip moon], ref?: false, numstat: ''
    )
    config = instance_double(Eli::Settings::Config, branches: %w[mars])

    expect(described_class.new(git, config).lines)
      .to eq(['pr/branches moon is not main, wip, done or mars'])
  end

  it 'gives the size line after the branch and stray lines' do
    git = instance_double(
      Eli::Git, repo?: true, branch: 'moon',
      heads: %w[main moon wip], ref?: false,
      numstat: "1\t0\ta.md\n" * 101
    )

    expect(described_class.new(git, config).lines)
      .to eq(
        [
          'pr/branch is moon, use wip',
          'pr/branches moon is not main, wip or done',
          'pr/size wip has 101 files and no done'
        ]
      )
  end

  it 'stops on an invalid config before any git check' do
    git = instance_double(Eli::Git)
    config = instance_double(Eli::Settings::Config)
    allow(config).to receive(:branches).and_raise(Eli::Error, 'bad')

    expect { described_class.new(git, config).lines }
      .to raise_error(Eli::Error, 'bad')
  end

  it 'sizes origin done and not the local done' do
    git = instance_double(
      Eli::Git, repo?: true, branch: 'wip',
      heads: %w[main wip done]
    )
    allow(git).to receive(:ref?).with('main').and_return(true)
    allow(git).to receive(:ref?).with('done').and_return(true)
    allow(git).to receive(:numstat).with('origin/main', 'heads/wip')
      .and_return('')
    allow(git).to receive(:numstat).with('origin/main', 'done')
      .and_return("1\t0\ta.md\n" * 3)
    allow(git).to receive(:numstat).with('origin/main', 'origin/done')
      .and_return("1\t0\ta.md\n" * 51)

    expect(described_class.new(git, config).lines).to eq([])
  end

  it 'is clean with a wip over the max when origin has a done' do
    git = instance_double(
      Eli::Git, repo?: true, branch: 'wip',
      heads: %w[main wip]
    )
    allow(git).to receive(:ref?).with('main').and_return(false)
    allow(git).to receive(:ref?).with('done').and_return(true)
    allow(git).to receive(:numstat).with('heads/main', 'heads/wip')
      .and_return("1\t0\ta.md\n" * 101)
    allow(git).to receive(:numstat).with('heads/main', 'origin/done')
      .and_return("1\t0\ta.md\n" * 51)

    expect(described_class.new(git, config).lines).to eq([])
  end

  it 'sizes wip against origin main and not the stale local main' do
    git = instance_double(
      Eli::Git, repo?: true, branch: 'wip', heads: %w[main wip]
    )
    allow(git).to receive(:ref?).with('main').and_return(true)
    allow(git).to receive(:ref?).with('done').and_return(false)
    allow(git).to receive(:numstat).with('origin/main', 'heads/wip')
      .and_return("1\t0\ta.md\n" * 60)
    allow(git).to receive(:numstat).with('origin/main', 'done').and_return('')

    expect(described_class.new(git, config).lines).to eq([])
  end

  it 'checks a dir through Git and Config' do
    git = instance_double(Eli::Git, repo?: false)
    allow(Eli::Git).to receive(:new).with('/moon').and_return(git)
    allow(Eli::Settings::Config).to receive(:new).with('/moon')
      .and_return(config)

    expect(described_class.check('/moon'))
      .to eq(['pr/repo is not a git repo'])
  end

  it 'reads the pr template before any git check' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'pr.yml'), "branches: main\n")
      stub_const('Eli::Template::DIR', dir)

      expect { described_class.new(instance_double(Eli::Git), config) }
        .to raise_error(Eli::Error, 'pr.yml branches: wants a list')
    end
  end

  {
    "sections: off\n" => '.eli.yml sections: invalid value "off"',
    "sections: [\n" => '.eli.yml does not parse',
    "- sol\n" => '.eli.yml is not a map',
    "patterns:\n  solo:\n    local: CLAUDE.local.md\n" =>
      '.eli.yml patterns: solo.local must have {name} one time'
  }.each do |text, fault|
    it "names #{fault} and halts" do
      Dir.mktmpdir do |dir|
        File.write(File.join(dir, '.eli.yml'), text)

        expect { Eli::Settings::Stack.new(dir).check }
          .to raise_error(Eli::Error, fault)
      end
    end
  end
end
