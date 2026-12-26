require 'fileutils'
require 'open3'
require 'rbconfig'
require 'tmpdir'

RSpec.describe Eli::CLI do
  include Capture

  let(:usage) do
    "usage: eli global | pr | local | rules | solo | idol | fork | PATH...\n"
  end

  it 'prints the usage and returns 0 for help' do
    expect { expect(described_class.new(%w[help]).run).to eq(0) }
      .to output(usage).to_stdout
  end

  it 'prints the usage for help when a file named help is in the folder' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'help'), '')
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[help]).run).to eq(0) }
          .to output(usage).to_stdout
      end
    end
  end

  it 'ships the readme in the gem' do
    path = File.expand_path('../../elint.gemspec', __dir__)

    expect(Gem::Specification.load(path).files).to include('README.md')
  end

  it 'runs local in ruby' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        expect(described_class.new(%w[local nope.md]).run)
          .to eq(2)
      end
    end
  end

  it 'runs fork in ruby' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[fork nope]).run).to eq(1) }
          .to output("usage: nope is not a folder\n").to_stderr
      end
    end
  end

  it 'runs local files in ruby' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        expect(
          described_class.new(%w[CLAUDE.local.md CLAUDE.local.mars.md]).run
        )
          .to eq(2)
      end
    end
  end

  it 'prints the rules in ruby' do
    expect { expect(described_class.new(%w[rules core]).run).to eq(0) }
      .to output(/\A- Each ruling is one line/).to_stdout
  end

  it 'prints an unknown rules list to stderr and returns 2' do
    expect { expect(described_class.new(%w[rules moon]).run).to eq(2) }
      .to output('').to_stdout
      .and output(
        "unknown rules list moon, use core, fork or local\n"
      ).to_stderr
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

  it 'names a word that ruby does not run on stderr and returns 1' do
    expect { expect(described_class.new(%w[agent]).run).to eq(1) }
      .to output('').to_stdout
      .and output("eli does not run \"agent\"\n").to_stderr
  end

  it 'names skill, a word that ruby does not run, and returns 1' do
    expect { expect(described_class.new(%w[skill]).run).to eq(1) }
      .to output('').to_stdout
      .and output("eli does not run \"skill\"\n").to_stderr
  end

  it 'names claude, a word that ruby does not run, and returns 1' do
    expect { expect(described_class.new(%w[claude]).run).to eq(1) }
      .to output('').to_stdout
      .and output("eli does not run \"claude\"\n").to_stderr
  end

  it 'names a file that is there and has no rules, and returns 1' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'notes.md'), "x\n")
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[notes.md]).run).to eq(1) }
          .to output('').to_stdout
          .and output("eli does not run \"notes.md\"\n").to_stderr
      end
    end
  end

  it 'skips a file with no rules that comes after a CLAUDE.md' do
    Dir.mktmpdir do |dir|
      put_file(dir, 'CLAUDE.md', "- one\n")
      put_file(dir, 'notes.md', "x\n")
      expect(run_in(dir, %w[CLAUDE.md notes.md])).to eq([0, '', ''])
    end
  end

  it 'skips a file with no rules that comes before a CLAUDE.md' do
    Dir.mktmpdir do |dir|
      put_file(dir, 'CLAUDE.md', "- one\n")
      put_file(dir, 'notes.md', "x\n")
      expect(run_in(dir, %w[notes.md CLAUDE.md])).to eq([0, '', ''])
    end
  end

  it 'skips a file with no rules when a folder is also given' do
    Dir.mktmpdir do |dir|
      put_file(dir, 'notes.md', "x\n")
      Dir.mkdir(File.join(dir, 'mars'))
      expect(run_in(dir, %w[notes.md mars])).to eq([0, '', ''])
    end
  end

  it 'names each file with no rules when no word has rules' do
    Dir.mktmpdir do |dir|
      put_file(dir, 'notes.md', "x\n")
      put_file(dir, 'other.md', "x\n")
      lines = "eli does not run \"notes.md\"\neli does not run \"other.md\"\n"
      expect(run_in(dir, %w[notes.md other.md])).to eq([1, '', lines])
    end
  end

  it 'says a missing file is no file when another file has no rules' do
    Dir.mktmpdir do |dir|
      put_file(dir, 'notes.md', "x\n")
      expect(run_in(dir, %w[notes.md nope.md]))
        .to eq([2, '', "no file nope.md\n"])
    end
  end

  it 'prints no local config line to stdout' do
    Dir.mktmpdir do |dir|
      File.write(
        File.join(dir, 'CLAUDE.local.md'), "## Rules\n\n- moon: main lane\n"
      )
      ['width: [', 'sections: off', 'width: 80'].each do |config|
        File.write(File.join(dir, '.eli.yml'), "#{config}\n")
        Dir.chdir(dir) do
          expect { described_class.new(%w[CLAUDE.local.md]).run }
            .to output('').to_stdout
        end
      end
    end
  end

  it 'leaves a local alone under the steps and bullet config' do
    Dir.mktmpdir do |dir|
      File.write(
        File.join(dir, 'CLAUDE.local.md'),
        "## Rules\n\n- moon: main lane for the moon work\n- mars: second lane\n"
      )
      File.write(
        File.join(dir, '.eli.yml'), "steps: 1\nstep: 10\nbullet: \"*\"\n"
      )
      Dir.chdir(dir) do
        expect { described_class.new(%w[CLAUDE.local.md]).run }
          .to output('').to_stdout
          .and output('').to_stderr
      end
    end
  end

  it 'says a missing SKILL.md is no file and returns 2' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[mars/SKILL.md]).run).to eq(2) }
          .to output('').to_stdout
          .and output("no file mars/SKILL.md\n").to_stderr
      end
    end
  end

  it 'checks a SKILL.md file given as the word and returns 1' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'mars'))
      File.write(File.join(dir, 'mars', 'SKILL.md'), "x\n")
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[mars/SKILL.md]).run).to eq(1) }
          .to output(
            "mars/SKILL.md:1 description missing\n" \
            "mars/SKILL.md:1 name missing\n"
          ).to_stdout
      end
    end
  end

  it 'prints nothing and returns 0 for a clean SKILL.md file' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      File.write(
        File.join(dir, 'moon', 'SKILL.md'),
        "---\nname: moon\ndescription: Fixture.\n---\n"
      )
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[moon/SKILL.md]).run).to eq(0) }
          .to output('').to_stdout
      end
    end
  end

  it 'prints the solo lines of a folder and returns 1' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[solo moon]).run).to eq(1) }
          .to output(
            "moon solo/claude has no file CLAUDE.md\n" \
            "moon solo/skill has no file .claude/skills/moon/SKILL.md\n" \
            "moon solo/agent has no file .claude/agents/moon.md\n"
          ).to_stdout
      end
    end
  end

  it 'lints a path such as ./solo as a folder and returns 0' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'solo'))
      File.write(File.join(dir, 'solo', 'CLAUDE.md'), "# Solo\n")
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[./solo]).run).to eq(0) }
          .to output('').to_stdout
      end
    end
  end

  it 'prints nothing and returns 0 for an agents folder with no md' do
    Dir.mktmpdir do |dir|
      put_file(dir, 'agents/notes.txt', "# Notes\n")
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[agents]).run).to eq(0) }
          .to output('').to_stdout
      end
    end
  end

  it 'prints the files of a folder typed with ./ with the ./' do
    Dir.mktmpdir do |dir|
      put_file(dir, 'agents/x.md', "---\ndescription: Fixture.\n---\n")
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[./agents]).run).to eq(1) }
          .to output("./agents/x.md:1 name missing\n").to_stdout
      end
    end
  end

  it 'prints one slash for a folder typed with a trailing slash' do
    Dir.mktmpdir do |dir|
      put_file(dir, 'agents/x.md', "---\ndescription: Fixture.\n---\n")
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[agents/]).run).to eq(1) }
          .to output("agents/x.md:1 name missing\n").to_stdout
      end
    end
  end

  def solo_files(dir)
    front = "---\nname: moon\ndescription: Fixture.\n---\n"
    put_file(dir, 'moon/CLAUDE.md', "# Moon\n\n* moon\n")
    put_file(dir, 'moon/.claude/skills/moon/SKILL.md', front)
    put_file(dir, 'moon/.claude/agents/moon.md', front)
  end

  def put_file(dir, rel, body)
    path = File.join(dir, rel)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, body)
  end

  def unlocked(path, mode)
    File.chmod(mode, path)
    yield
  ensure
    File.chmod(0o755, path)
  end

  it 'reports an unreadable file and lints the other files' do
    Dir.mktmpdir do |dir|
      solo_files(dir)
      skill = File.join(dir, 'moon', '.claude', 'skills', 'moon', 'SKILL.md')
      Dir.chdir(dir) do
        unlocked(skill, 0o000) do
          expect { expect(described_class.new(%w[solo moon]).run).to eq(2) }
            .to output("moon/CLAUDE.md:3 bullet * must be -\n").to_stdout
            .and output("moon/.claude/skills/moon/SKILL.md cannot be read\n")
            .to_stderr
        end
      end
    end
  end

  it 'reports a UTF-16 skill as not UTF-8 and lints the other files' do
    Dir.mktmpdir do |dir|
      solo_files(dir)
      skill = File.join(dir, 'moon', '.claude', 'skills', 'moon', 'SKILL.md')
      File.binwrite(skill, "\uFEFF#{File.read(skill)}".encode('UTF-16LE'))
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[solo moon]).run).to eq(2) }
          .to output("moon/CLAUDE.md:3 bullet * must be -\n").to_stdout
          .and output("moon/.claude/skills/moon/SKILL.md is not UTF-8\n")
          .to_stderr
      end
    end
  end

  it 'exits 2 and names a UTF-16 skill given by its path' do
    Dir.mktmpdir do |dir|
      solo_files(dir)
      skill = File.join(dir, 'moon', '.claude', 'skills', 'moon', 'SKILL.md')
      File.binwrite(skill, "\uFEFF#{File.read(skill)}".encode('UTF-16LE'))

      expect(run_in(dir, ['moon/.claude/skills/moon/SKILL.md']))
        .to eq([2, '', "moon/.claude/skills/moon/SKILL.md is not UTF-8\n"])
    end
  end

  it 'reports an unreadable folder once and gives no missing files' do
    Dir.mktmpdir do |dir|
      solo_files(dir)
      claude = File.join(dir, 'moon', '.claude')
      Dir.chdir(dir) do
        [0o000, 0o644].each do |mode|
          unlocked(claude, mode) do
            expect { expect(described_class.new(%w[solo moon]).run).to eq(2) }
              .to output("moon/CLAUDE.md:3 bullet * must be -\n").to_stdout
              .and output("moon/.claude cannot be read\n").to_stderr
          end
        end
      end
    end
  end

  it 'checks the files of a folder that can be entered but not listed' do
    Dir.mktmpdir do |dir|
      solo_files(dir)
      claude = File.join(dir, 'moon', '.claude')
      Dir.chdir(dir) do
        unlocked(claude, 0o311) do
          expect { expect(described_class.new(%w[solo moon]).run).to eq(1) }
            .to output("moon/CLAUDE.md:3 bullet * must be -\n").to_stdout
            .and output('').to_stderr
        end
      end
    end
  end

  it 'reports a folder that cannot be read and lints the other files' do
    Dir.mktmpdir do |dir|
      put_file(dir, 'CLAUDE.md', "# Moon\n\n* moon\n")
      put_file(dir, 'locked/notes.txt', "moon\n")
      Dir.chdir(dir) do
        unlocked(File.join(dir, 'locked'), 0o000) do
          expect { expect(described_class.new(%w[.]).run).to eq(2) }
            .to output("CLAUDE.md:3 bullet * must be -\n").to_stdout
            .and output("locked cannot be read\n").to_stderr
        end
      end
    end
  end

  it 'reports a folder that can be listed but not entered' do
    Dir.mktmpdir do |dir|
      front = "---\nname: nox\ndescription: Fixture.\n---\n"
      put_file(dir, 'CLAUDE.md', "# Moon\n\n* moon\n")
      put_file(dir, 'nox/SKILL.md', front)
      Dir.chdir(dir) do
        unlocked(File.join(dir, 'nox'), 0o644) do
          expect { expect(described_class.new(%w[.]).run).to eq(2) }
            .to output("CLAUDE.md:3 bullet * must be -\n").to_stdout
            .and output("nox cannot be read\n").to_stderr
        end
      end
    end
  end

  it 'reports a folder local can list but not enter' do
    Dir.mktmpdir do |dir|
      put_file(dir, 'CLAUDE.local.md', "## Rules\n\n- moon: main lane\n")
      put_file(dir, 'nox/notes.txt', "moon\n")
      Dir.chdir(dir) do
        unlocked(File.join(dir, 'nox'), 0o644) do
          expect { expect(described_class.new(%w[local .]).run).to eq(2) }
            .to output('').to_stdout
            .and output("nox cannot be read\n").to_stderr
        end
      end
    end
  end

  it 'gives no pattern lines for a broken config' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      File.write(File.join(dir, 'moon', 'CLAUDE.md'), "# Moon\n")
      File.write(File.join(dir, '.eli.yml'), "width: [\n")
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[solo moon]).run).to eq(2) }
          .to output('').to_stdout
          .and output(".eli.yml does not parse\n").to_stderr
      end
    end
  end

  it 'names a .eli.yml fault on stderr for local, a file and pr' do
    Dir.mktmpdir do |dir|
      put_file(dir, 'CLAUDE.local.md', "## Rules\n\n* moon: main lane\n")
      put_file(dir, '.eli.yml', "sections: off\n")
      Dir.chdir(dir) do
        %w[local CLAUDE.local.md pr].each do |word|
          expect { expect(described_class.new([word]).run).to eq(2) }
            .to output('').to_stdout
            .and output(".eli.yml sections: invalid value \"off\"\n").to_stderr
        end
      end
    end
  end

  it 'names an unknown rule once and lints on for local, a file and pr' do
    Dir.mktmpdir do |dir|
      put_file(dir, 'CLAUDE.local.md', "## Rules\n\n* moon: main lane\n")
      put_file(dir, '.eli.yml', "colour: red\n")
      Dir.chdir(dir) do
        {
          %w[local CLAUDE.local.md] => "CLAUDE.local.md:3 bullet * must be -\n",
          %w[CLAUDE.local.md] => "CLAUDE.local.md:3 bullet * must be -\n",
          %w[pr] => "pr/repo is not a git repo\n"
        }.each do |argv, out|
          expect { expect(described_class.new(argv).run).to eq(2) }
            .to output(out).to_stdout
            .and output(".eli.yml unknown rule colour\n").to_stderr
        end
      end
    end
  end

  {
    "sections: off\n" => '.eli.yml sections: invalid value "off"',
    "patterns:\n  solo:\n    local: CLAUDE.local.md\n" =>
      '.eli.yml patterns: solo.local must have {name} one time',
    "sections: [\n" => '.eli.yml does not parse',
    "- sol\n" => '.eli.yml is not a map',
    "sections: !!binary /w==\n" =>
      '.eli.yml has a tag !!binary, eli takes no tags',
    "x: !ruby/object:Object {}\n" =>
      '.eli.yml has a tag !ruby/object:Object, eli takes no tags'
  }.each do |text, fault|
    it "names #{fault} on stderr for eli . and returns 2" do
      Dir.mktmpdir do |dir|
        put_file(dir, '.eli.yml', text)
        Dir.chdir(dir) do
          expect { expect(described_class.new(%w[.]).run).to eq(2) }
            .to output('').to_stdout
            .and output("#{fault}\n").to_stderr
        end
      end
    end
  end

  it 'keeps the hits of a config with an unknown rule' do
    Dir.mktmpdir do |dir|
      solo_files(dir)
      File.write(File.join(dir, '.eli.yml'), "bogus: 1\n")
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[solo moon]).run).to eq(2) }
          .to output("moon/CLAUDE.md:3 bullet * must be -\n").to_stdout
          .and output(".eli.yml unknown rule bogus\n").to_stderr
      end
    end
  end

  it 'names a pattern with no folder on stderr and returns 1' do
    expect { expect(described_class.new(%w[solo]).run).to eq(1) }
      .to output('').to_stdout
      .and output("usage: solo needs a folder\n").to_stderr
  end

  it 'names the root folder on stderr and returns 1' do
    expect { expect(described_class.new(%w[solo /]).run).to eq(1) }
      .to output('').to_stdout
      .and output("usage: solo needs a named folder\n").to_stderr
  end

  it 'names a folder that is not there and checks no other folder' do
    Dir.mktmpdir do |dir|
      solo_files(dir)
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[solo nope moon]).run).to eq(1) }
          .to output('').to_stdout
          .and output("usage: nope is not a folder\n").to_stderr
      end
    end
  end

  it 'says a missing path with a slash is no file and returns 2' do
    expect { expect(described_class.new(%w[../global]).run).to eq(2) }
      .to output('').to_stdout
      .and output("no file ../global\n").to_stderr
  end

  it 'says a missing markdown file is no file and returns 2' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[nothere.md]).run).to eq(2) }
          .to output('').to_stdout
          .and output("no file nothere.md\n").to_stderr
      end
    end
  end

  it 'names each missing file and lints none of the others' do
    Dir.mktmpdir do |dir|
      put_file(dir, 'CLAUDE.md', "# Moon\n\n* moon\n")
      words = %w[CLAUDE.md nope.md nothere.md]
      Dir.chdir(dir) do
        expect { expect(described_class.new(words).run).to eq(2) }
          .to output('').to_stdout
          .and output("no file nope.md\nno file nothere.md\n").to_stderr
      end
    end
  end

  it 'checks a SKILL.md and a CLAUDE.md given as two words and returns 1' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.md'), "- one\n")
      File.write(File.join(dir, 'SKILL.md'), "x\n")
      Dir.chdir(dir) do
        words = %w[CLAUDE.md SKILL.md]
        expect { expect(described_class.new(words).run).to eq(1) }
          .to output(
            "SKILL.md:1 description missing\n" \
            "SKILL.md:1 name missing\n"
          ).to_stdout
          .and output('').to_stderr
      end
    end
  end

  it 'checks the SKILL.md of a folder and returns 1' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'mars'))
      File.write(File.join(dir, 'mars', 'SKILL.md'), "x\n")
      Dir.chdir(dir) do
        expect { expect(described_class.new(%w[mars]).run).to eq(1) }
          .to output(
            "mars/SKILL.md:1 description missing\n" \
            "mars/SKILL.md:1 name missing\n"
          ).to_stdout
      end
    end
  end

  it 'checks an agent given as its file name from its own folder' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'agents'))
      File.write(
        File.join(dir, 'agents', 'mars.md'), "---\ndescription: Fixture.\n---\n"
      )
      Dir.chdir(File.join(dir, 'agents')) do
        expect { expect(described_class.new(%w[mars.md]).run).to eq(1) }
          .to output("mars.md:1 name missing\n").to_stdout
      end
    end
  end

  it 'checks the agents of its own agents folder given as a dot' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'agents'))
      File.write(
        File.join(dir, 'agents', 'mars.md'), "---\ndescription: Fixture.\n---\n"
      )
      Dir.chdir(File.join(dir, 'agents')) do
        expect { expect(described_class.new(%w[.]).run).to eq(1) }
          .to output("mars.md:1 name missing\n").to_stdout
      end
    end
  end

  it 'prints the usage to stderr and returns 1 with no word' do
    expect { expect(described_class.new([]).run).to eq(1) }
      .to output('').to_stdout
      .and output(usage).to_stderr
  end

  it 'refuses a path after global and checks nothing, returns 1' do
    Dir.mktmpdir do |home|
      expect { expect(described_class.new(%w[global x.md], home).run).to eq(1) }
        .to output('').to_stdout
        .and output("usage: global takes no path\n").to_stderr
    end
  end

  it 'refuses an empty path after global and returns 1' do
    Dir.mktmpdir do |home|
      expect { expect(described_class.new(['global', ''], home).run).to eq(1) }
        .to output('').to_stdout
        .and output("usage: global takes no path\n").to_stderr
    end
  end

  it 'refuses a word after pr and returns 1' do
    expect { expect(described_class.new(%w[pr main]).run).to eq(1) }
      .to output('').to_stdout
      .and output("usage: pr takes no word\n").to_stderr
  end

  it 'runs only global, pr and local of the templates' do
    names = Dir[File.join(Eli::Template::DIR, '*.yml')]
      .map { |path| File.basename(path, '.yml') }
    expect(names - %w[global pr local]).not_to be_empty

    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        (names - %w[global pr local]).each do |name|
          expect { expect(described_class.new([name]).run).to eq(1) }
            .to output('').to_stdout
            .and output("eli does not run \"#{name}\"\n").to_stderr
        end
      end
    end
  end

  it 'prints the global lines of the home and returns 1' do
    Dir.mktmpdir do |home|
      put_file(home, '.claude/CLAUDE.md', "x\n" * 201)

      expect { expect(described_class.new(%w[global], home).run).to eq(1) }
        .to output("~/.claude/CLAUDE.md:201 lines 201 > 200\n").to_stdout
    end
  end

  it 'prints nothing and returns 0 when global is clean' do
    Dir.mktmpdir do |home|
      put_file(home, '.claude/CLAUDE.md', "# Moon\n")

      expect { expect(described_class.new(%w[global], home).run).to eq(0) }
        .to output('').to_stdout
    end
  end

  it 'names each tag of the global config on stderr and returns 2' do
    Dir.mktmpdir do |home|
      put_file(home, '.claude/CLAUDE.md', "# Moon\n")
      put_file(home, '.claude/.eli.yml', "x: !foo 1\ny: !!binary /w==\n")

      expect { expect(described_class.new(%w[global], home).run).to eq(2) }
        .to output('').to_stdout
        .and output(
          "~/.claude/.eli.yml has a tag !foo, eli takes no tags\n" \
          "~/.claude/.eli.yml has a tag !!binary, eli takes no tags\n"
        ).to_stderr
    end
  end

  it 'prints a missing global CLAUDE.md to stderr and returns 2' do
    Dir.mktmpdir do |home|
      expect { expect(described_class.new(%w[global], home).run).to eq(2) }
        .to output('').to_stdout
        .and output("no ~/.claude/CLAUDE.md\n").to_stderr
    end
  end

  it 'shows a bell in a word on stderr as \x07' do
    expect { expect(described_class.new(["a\u0007b"]).run).to eq(1) }
      .to output('').to_stdout
      .and output("eli does not run \"a\\x07b\"\n").to_stderr
  end

  it 'shows an escape in a word on stderr as \x1b' do
    expect { expect(described_class.new(["a\e[31m"]).run).to eq(1) }
      .to output('').to_stdout
      .and output("eli does not run \"a\\x1b[31m\"\n").to_stderr
  end

  it 'leaves an accent and an emoji in a word on stderr' do
    expect { expect(described_class.new(['café🎉']).run).to eq(1) }
      .to output('').to_stdout
      .and output("eli does not run \"café🎉\"\n").to_stderr
  end

  it 'reads a fork file with an accent in its name under the C locale' do
    bin = File.expand_path('../../bin/eli', __dir__)
    name = 'CLAUDE.local.café.md'
    content = "## Rules\n- cukes: write it\n## Locals\n"
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, name), content)
      out, = Open3.capture2e(
        { 'LC_ALL' => 'C' }, RbConfig.ruby, bin, 'local', name, chdir: dir
      )

      expect(out.dup.force_encoding(Encoding::UTF_8))
        .to eq(
          "CLAUDE.local.café.md:1 local/shape a fork has no \"## Riley\"\n" \
          "CLAUDE.local.café.md:3 local/shape " \
          "\"## Locals\" is not for a fork, " \
          "use \"## Riley\", \"## Todo\", \"## Plans\", " \
          "\"## Cards\" or \"## Rules\"\n"
        )
    end
  end
end
