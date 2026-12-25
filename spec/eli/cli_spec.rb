require 'fileutils'
require 'tmpdir'

RSpec.describe Eli::CLI do
  it 'prints the usage and returns 0 for help' do
    expect(Eli::Npm).not_to receive(:new)

    expect { expect(described_class.new(%w[help]).run).to eq(0) }
      .to output("usage: eli global | pr | local | rules\n").to_stdout
  end

  it 'prints the usage for help when a file named help is in the folder' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'help'), '')
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[help]).run).to eq(0) }
          .to output("usage: eli global | pr | local | rules\n").to_stdout
      end
    end
  end

  it 'ships the readme in the gem' do
    path = File.expand_path('../../elint.gemspec', __dir__)

    expect(Gem::Specification.load(path).files).to include('README.md')
  end

  it 'runs local in ruby without the npm eli' do
    expect(Eli::Npm).not_to receive(:new)
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) { expect(described_class.new(%w[local nope.md]).run).to eq(2) }
    end
  end

  it 'runs local files in ruby without the npm eli' do
    expect(Eli::Npm).not_to receive(:new)
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        expect(described_class.new(%w[CLAUDE.local.md CLAUDE.local.mars.md]).run).to eq(2)
      end
    end
  end

  it 'hands a mix of local and other files to the npm eli' do
    npm = instance_double(Eli::Npm, run: 3)
    allow(Eli::Npm).to receive(:new).with(%w[CLAUDE.local.md SKILL.md]).and_return(npm)

    expect(described_class.new(%w[CLAUDE.local.md SKILL.md]).run).to eq(3)
  end

  it 'hands a file that only ends in CLAUDE.local.md to the npm eli' do
    npm = instance_double(Eli::Npm, run: 0)
    allow(Eli::Npm).to receive(:new).with(%w[xCLAUDE.local.md]).and_return(npm)

    expect(described_class.new(%w[xCLAUDE.local.md]).run).to eq(0)
  end

  it 'prints the rules in ruby without the npm eli' do
    expect(Eli::Npm).not_to receive(:new)

    expect { expect(described_class.new(%w[rules core]).run).to eq(0) }
      .to output(/\A- Each ruling is one line/).to_stdout
  end

  it 'prints an unknown rules list to stderr and returns 2' do
    expect { expect(described_class.new(%w[rules moon]).run).to eq(2) }
      .to output('').to_stdout
      .and output("unknown rules list moon, use core, fork or local\n").to_stderr
  end

  it 'prints the pr lines and returns 1' do
    allow(Eli::Pr).to receive(:check).and_return(['pr/x is bad'])
    cli = described_class.new(%w[pr])

    expect { expect(cli.run).to eq(1) }
      .to output("pr/x is bad\n").to_stdout
  end

  it 'prints nothing and returns 0 when pr is clean' do
    allow(Eli::Pr).to receive(:check).and_return([])
    cli = described_class.new(%w[pr])

    expect { expect(cli.run).to eq(0) }.to output('').to_stdout
  end

  it 'prints a config error to stderr and returns 2' do
    allow(Eli::Pr).to receive(:check)
      .and_raise(Eli::Error, '.eli.yml branches: invalid value 5')
    cli = described_class.new(%w[pr])

    expect { expect(cli.run).to eq(2) }
      .to output('').to_stdout
      .and output(".eli.yml branches: invalid value 5\n").to_stderr
  end

  it 'hands a word that is not in the table to the npm eli' do
    npm = instance_double(Eli::Npm, run: 4)
    allow(Eli::Npm).to receive(:new).with(%w[SKILL.md]).and_return(npm)

    expect(described_class.new(%w[SKILL.md]).run).to eq(4)
  end

  it 'hands a word with a slash to the npm eli' do
    npm = instance_double(Eli::Npm, run: 6)
    allow(Eli::Npm).to receive(:new).with(%w[../global]).and_return(npm)

    expect(described_class.new(%w[../global]).run).to eq(6)
  end

  it 'hands no word to the npm eli' do
    npm = instance_double(Eli::Npm, run: 5)
    allow(Eli::Npm).to receive(:new).with([]).and_return(npm)

    expect(described_class.new([]).run).to eq(5)
  end

  it 'prints the npm eli error to stderr and returns 2' do
    npm = instance_double(Eli::Npm)
    allow(npm).to receive(:run).and_raise(Eli::Error, 'no npm eli on the PATH')
    allow(Eli::Npm).to receive(:new).with(%w[SKILL.md]).and_return(npm)
    cli = described_class.new(%w[SKILL.md])

    expect { expect(cli.run).to eq(2) }
      .to output('').to_stdout
      .and output("no npm eli on the PATH\n").to_stderr
  end

  context 'with a template that has an unknown key' do
    let(:dir) { Dir.mktmpdir }

    before do
      File.write(File.join(dir, 'moon.yml'), "file: ~/moon.md\nbulets: 1\n")
      stub_const('Eli::Template::DIR', dir)
    end

    after { FileUtils.remove_entry(dir) }

    it 'prints the unknown key to stderr and returns 2' do
      cli = described_class.new(%w[moon])

      expect { expect(cli.run).to eq(2) }
        .to output('').to_stdout
        .and output("moon.yml bulets: unknown key\n").to_stderr
    end
  end

  it 'prints the global lines and returns 1' do
    lint = instance_double(Eli::Lint, lines: ['~/.claude/CLAUDE.md:201 lines 201 > 200'])
    allow(Eli::Lint).to receive(:new).with('global').and_return(lint)
    cli = described_class.new(%w[global])

    expect { expect(cli.run).to eq(1) }
      .to output("~/.claude/CLAUDE.md:201 lines 201 > 200\n").to_stdout
  end

  it 'prints nothing and returns 0 when global is clean' do
    lint = instance_double(Eli::Lint, lines: [])
    allow(Eli::Lint).to receive(:new).with('global').and_return(lint)
    cli = described_class.new(%w[global])

    expect(Eli::Npm).not_to receive(:new)
    expect { expect(cli.run).to eq(0) }.to output('').to_stdout
  end

  it 'prints a missing global CLAUDE.md to stderr and returns 2' do
    lint = instance_double(Eli::Lint)
    allow(lint).to receive(:lines).and_raise(Eli::Error, 'no ~/.claude/CLAUDE.md')
    allow(Eli::Lint).to receive(:new).with('global').and_return(lint)
    cli = described_class.new(%w[global])

    expect { expect(cli.run).to eq(2) }
      .to output('').to_stdout
      .and output("no ~/.claude/CLAUDE.md\n").to_stderr
  end
end
