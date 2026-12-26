require 'fileutils'
require 'open3'
require 'rbconfig'
require 'tmpdir'

RSpec.describe Eli::CLI do
  include Capture

  around do |example|
    Dir.mktmpdir do |tmp|
      Dir.chdir(File.realpath(tmp)) { example.run }
    end
  end

  def dir = Dir.pwd
  def home = "#{dir}/home"
  def run(*words) = run_in(dir, words)
  def bullet(file, line) = "#{file}:#{line} bullet * must be -\n"
  def gone(slot, path) = "moon solo/#{slot} has no file #{path}\n"
  def tag(name) = "~/.claude/.eli.yml has a tag #{name}, eli takes no tags\n"
  def fork_row(file, line, text) = "#{file}:#{line} local/shape #{text}\n"

  def fork_rows(file, one, three)
    late = '"## Locals" is not for a fork, use "## Riley", ' \
           '"## Todo", "## Plans", "## Cards" or "## Rules"'
    fork_row(file, one, 'a fork has no "## Riley"') +
      fork_row(file, three, late)
  end

  let(:usage) do
    "usage: eli global | pr | local | rules | solo | idol | fork | PATH...\n"
  end

  it 'prints the usage and returns 0 for help' do
    expect { expect(described_class.new(%w[help]).run).to eq(0) }
      .to output(usage).to_stdout
  end

  it 'prints the usage for help when a file named help is in the folder' do
    put_file(dir, 'help', '')
    expect { expect(described_class.new(%w[help]).run).to eq(0) }
      .to output(usage).to_stdout
  end

  it 'ships the readme in the gem' do
    path = File.expand_path('../../elint.gemspec', __dir__)
    expect(Gem::Specification.load(path).files).to include('README.md')
  end

  it 'runs local in ruby' do
    expect(described_class.new(%w[local nope.md]).run).to eq(2)
  end

  it 'runs fork in ruby' do
    expect { expect(described_class.new(%w[fork nope]).run).to eq(1) }
      .to output("usage: nope is not a folder\n").to_stderr
  end

  it 'runs local files in ruby' do
    words = %w[CLAUDE.local.md CLAUDE.local.mars.md]
    expect(described_class.new(words).run).to eq(2)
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
    expect { expect(described_class.new(%w[pr]).run).to eq(1) }
      .to output("pr/x is bad\n").to_stdout
  end

  it 'prints nothing and returns 0 when pr is clean' do
    allow(Eli::Pr).to receive(:check).and_return([])
    expect { expect(described_class.new(%w[pr]).run).to eq(0) }
      .to output('').to_stdout
  end

  it 'prints a config error to stderr and returns 2' do
    error = '.eli.yml branches: invalid value 5'
    allow(Eli::Pr).to receive(:check).and_raise(Eli::Error, error)
    expect { expect(described_class.new(%w[pr]).run).to eq(2) }
      .to output('').to_stdout
      .and output("#{error}\n").to_stderr
  end

  it 'names agent on stderr, a word that ruby does not run' do
    expect(run('agent')).to eq([1, '', "eli does not run \"agent\"\n"])
  end

  it 'names skill on stderr, a word that ruby does not run' do
    expect(run('skill')).to eq([1, '', "eli does not run \"skill\"\n"])
  end

  it 'names claude on stderr, a word that ruby does not run' do
    expect(run('claude')).to eq([1, '', "eli does not run \"claude\"\n"])
  end

  it 'names a file that is there and has no rules, and returns 1' do
    put_file(dir, 'notes.md', "x\n")
    expect(run('notes.md')).to eq([1, '', "eli does not run \"notes.md\"\n"])
  end

  it 'skips a file with no rules that comes after a CLAUDE.md' do
    put_file(dir, 'CLAUDE.md', "- one\n")
    put_file(dir, 'notes.md', "x\n")
    expect(run('CLAUDE.md', 'notes.md')).to eq([0, '', ''])
  end

  it 'skips a file with no rules that comes before a CLAUDE.md' do
    put_file(dir, 'CLAUDE.md', "- one\n")
    put_file(dir, 'notes.md', "x\n")
    expect(run('notes.md', 'CLAUDE.md')).to eq([0, '', ''])
  end

  it 'skips a file with no rules when a folder is also given' do
    put_file(dir, 'notes.md', "x\n")
    Dir.mkdir(File.join(dir, 'mars'))
    expect(run('notes.md', 'mars')).to eq([0, '', ''])
  end

  it 'names each file with no rules when no word has rules' do
    put_file(dir, 'notes.md', "x\n")
    put_file(dir, 'other.md', "x\n")
    lines = "eli does not run \"notes.md\"\neli does not run \"other.md\"\n"
    expect(run('notes.md', 'other.md')).to eq([1, '', lines])
  end

  it 'says a missing file is no file when another file has no rules' do
    put_file(dir, 'notes.md', "x\n")
    expect(run('notes.md', 'nope.md'))
      .to eq([2, '', "no file nope.md\n"])
  end

  it 'prints no local config line to stdout' do
    put_file(dir, 'CLAUDE.local.md', "## Rules\n\n- moon: main lane\n")
    ['width: [', 'sections: off', 'width: 80'].each do |config|
      put_file(dir, '.eli.yml', "#{config}\n")
      expect(run('CLAUDE.local.md')[1]).to eq('')
    end
  end

  it 'leaves a local alone under the steps and bullet config' do
    rules = "## Rules\n\n- moon: main lane for the moon work\n"
    put_file(dir, 'CLAUDE.local.md', "#{rules}- mars: second lane\n")
    put_file(dir, '.eli.yml', "steps: 1\nstep: 10\nbullet: \"*\"\n")
    expect(run('CLAUDE.local.md')[1..]).to eq(['', ''])
  end

  it 'says a missing SKILL.md is no file and returns 2' do
    expect { expect(described_class.new(%w[mars/SKILL.md]).run).to eq(2) }
      .to output('').to_stdout
      .and output("no file mars/SKILL.md\n").to_stderr
  end

  it 'checks a SKILL.md file given as the word and returns 1' do
    put_file(dir, 'mars/SKILL.md', "x\n")
    out = "mars/SKILL.md:1 description missing\n" \
          "mars/SKILL.md:1 name missing\n"
    expect { expect(described_class.new(%w[mars/SKILL.md]).run).to eq(1) }
      .to output(out).to_stdout
  end

  it 'prints nothing and returns 0 for a clean SKILL.md file' do
    front = "---\nname: moon\ndescription: Fixture.\n---\n"
    put_file(dir, 'moon/SKILL.md', front)
    expect { expect(described_class.new(%w[moon/SKILL.md]).run).to eq(0) }
      .to output('').to_stdout
  end

  it 'prints the solo lines of a folder and returns 1' do
    Dir.mkdir(File.join(dir, 'moon'))
    out = gone('claude', 'CLAUDE.md')
    out += gone('skill', '.claude/skills/moon/SKILL.md')
    out += gone('agent', '.claude/agents/moon.md')
    expect(run('solo', 'moon')).to eq([1, out, ''])
  end

  it 'lints a path such as ./solo as a folder and returns 0' do
    put_file(dir, 'solo/CLAUDE.md', "# Solo\n")
    expect { expect(described_class.new(%w[./solo]).run).to eq(0) }
      .to output('').to_stdout
  end

  it 'prints nothing and returns 0 for an agents folder with no md' do
    put_file(dir, 'agents/notes.txt', "# Notes\n")
    expect { expect(described_class.new(%w[agents]).run).to eq(0) }
      .to output('').to_stdout
  end

  it 'prints the files of a folder typed with ./ with the ./' do
    put_file(dir, 'agents/x.md', "---\ndescription: Fixture.\n---\n")
    expect { expect(described_class.new(%w[./agents]).run).to eq(1) }
      .to output("./agents/x.md:1 name missing\n").to_stdout
  end

  it 'prints one slash for a folder typed with a trailing slash' do
    put_file(dir, 'agents/x.md', "---\ndescription: Fixture.\n---\n")
    expect { expect(described_class.new(%w[agents/]).run).to eq(1) }
      .to output("agents/x.md:1 name missing\n").to_stdout
  end

  def solo_files(dir)
    front = "---\nname: moon\ndescription: Fixture.\n---\n"
    put_file(dir, 'moon/CLAUDE.md', "# Moon\n\n* moon\n")
    put_file(dir, 'moon/.claude/skills/moon/SKILL.md', front)
    put_file(dir, 'moon/.claude/agents/moon.md', front)
  end

  def skill(dir)
    File.join(dir, 'moon', '.claude', 'skills', 'moon', 'SKILL.md')
  end

  def put_file(dir, rel, body)
    path = File.join(dir, rel)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, body)
  end

  def utf16(path)
    File.binwrite(path, "\uFEFF#{File.read(path)}".encode('UTF-16LE'))
  end

  def under_c(*words)
    bin = File.expand_path('../../bin/eli', __dir__)
    env = { 'LC_ALL' => 'C' }
    out, = Open3.capture2e(env, RbConfig.ruby, bin, *words, chdir: dir)
    out.dup.force_encoding(Encoding::UTF_8)
  end

  def unlocked(path, mode)
    File.chmod(mode, path)
    yield
  ensure
    File.chmod(0o755, path)
  end

  def names
    Dir[File.join(Eli::Template::DIR, '*.yml')]
      .map { |path| File.basename(path, '.yml') }
  end

  it 'reports an unreadable file and lints the other files' do
    solo_files(dir)
    got = unlocked(skill(dir), 0o000) { run('solo', 'moon') }
    err = "moon/.claude/skills/moon/SKILL.md cannot be read\n"
    expect(got).to eq([2, bullet('moon/CLAUDE.md', 3), err])
  end

  it 'reports a UTF-16 skill as not UTF-8 and lints the other files' do
    solo_files(dir)
    utf16(skill(dir))
    got = run('solo', 'moon')
    err = "moon/.claude/skills/moon/SKILL.md is not UTF-8\n"
    expect(got).to eq([2, bullet('moon/CLAUDE.md', 3), err])
  end

  it 'exits 2 and names a UTF-16 skill given by its path' do
    solo_files(dir)
    utf16(skill(dir))
    expect(run('moon/.claude/skills/moon/SKILL.md'))
      .to eq([2, '', "moon/.claude/skills/moon/SKILL.md is not UTF-8\n"])
  end

  it 'reports an unreadable folder at 0o000 once, with no missing files' do
    solo_files(dir)
    claude = File.join(dir, 'moon', '.claude')
    got = unlocked(claude, 0o000) { run('solo', 'moon') }
    err = "moon/.claude cannot be read\n"
    expect(got).to eq([2, bullet('moon/CLAUDE.md', 3), err])
  end

  it 'reports an unreadable folder at 0o644 once, with no missing files' do
    solo_files(dir)
    claude = File.join(dir, 'moon', '.claude')
    got = unlocked(claude, 0o644) { run('solo', 'moon') }
    err = "moon/.claude cannot be read\n"
    expect(got).to eq([2, bullet('moon/CLAUDE.md', 3), err])
  end

  it 'checks the files of a folder that can be entered but not listed' do
    solo_files(dir)
    claude = File.join(dir, 'moon', '.claude')
    got = unlocked(claude, 0o311) { run('solo', 'moon') }
    expect(got).to eq([1, bullet('moon/CLAUDE.md', 3), ''])
  end

  it 'reports a folder that cannot be read and lints the other files' do
    put_file(dir, 'CLAUDE.md', "# Moon\n\n* moon\n")
    put_file(dir, 'locked/notes.txt', "moon\n")
    got = unlocked(File.join(dir, 'locked'), 0o000) { run('.') }
    err = "locked cannot be read\n"
    expect(got).to eq([2, bullet('CLAUDE.md', 3), err])
  end

  it 'reports a folder that can be listed but not entered' do
    front = "---\nname: nox\ndescription: Fixture.\n---\n"
    put_file(dir, 'CLAUDE.md', "# Moon\n\n* moon\n")
    put_file(dir, 'nox/SKILL.md', front)
    got = unlocked(File.join(dir, 'nox'), 0o644) { run('.') }
    expect(got).to eq([2, bullet('CLAUDE.md', 3), "nox cannot be read\n"])
  end

  it 'reports a folder local can list but not enter' do
    put_file(dir, 'CLAUDE.local.md', "## Rules\n\n- moon: main lane\n")
    put_file(dir, 'nox/notes.txt', "moon\n")
    got = unlocked(File.join(dir, 'nox'), 0o644) { run('local', '.') }
    expect(got).to eq([2, '', "nox cannot be read\n"])
  end

  it 'gives no pattern lines for a broken config' do
    put_file(dir, 'moon/CLAUDE.md', "# Moon\n")
    put_file(dir, '.eli.yml', "width: [\n")
    expect { expect(described_class.new(%w[solo moon]).run).to eq(2) }
      .to output('').to_stdout
      .and output(".eli.yml does not parse\n").to_stderr
  end

  it 'names a .eli.yml fault for local, a file and pr' do
    put_file(dir, 'CLAUDE.local.md', "## Rules\n\n* moon: main lane\n")
    put_file(dir, '.eli.yml', "sections: off\n")
    got = %w[local CLAUDE.local.md pr].map { |word| run(word) }
    fault = ".eli.yml sections: invalid value \"off\"\n"
    expect(got).to all(eq([2, '', fault]))
  end

  it 'names an unknown rule once for local with its file' do
    put_file(dir, 'CLAUDE.local.md', "## Rules\n\n* moon: main lane\n")
    put_file(dir, '.eli.yml', "colour: red\n")
    err = ".eli.yml unknown rule colour\n"
    expect(run('local', 'CLAUDE.local.md'))
      .to eq([2, bullet('CLAUDE.local.md', 3), err])
  end

  it 'names an unknown rule once for the file and lints on' do
    put_file(dir, 'CLAUDE.local.md', "## Rules\n\n* moon: main lane\n")
    put_file(dir, '.eli.yml', "colour: red\n")
    err = ".eli.yml unknown rule colour\n"
    expect(run('CLAUDE.local.md'))
      .to eq([2, bullet('CLAUDE.local.md', 3), err])
  end

  it 'names an unknown rule once for pr and lints on' do
    put_file(dir, 'CLAUDE.local.md', "## Rules\n\n* moon: main lane\n")
    put_file(dir, '.eli.yml', "colour: red\n")
    err = ".eli.yml unknown rule colour\n"
    expect(run('pr')).to eq([2, "pr/repo is not a git repo\n", err])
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
      put_file(dir, '.eli.yml', text)
      expect { expect(described_class.new(%w[.]).run).to eq(2) }
        .to output('').to_stdout
        .and output("#{fault}\n").to_stderr
    end
  end

  it 'keeps the hits of a config with an unknown rule' do
    solo_files(dir)
    put_file(dir, '.eli.yml', "bogus: 1\n")
    expect(run('solo', 'moon'))
      .to eq([2, bullet('moon/CLAUDE.md', 3), ".eli.yml unknown rule bogus\n"])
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
    solo_files(dir)
    expect { expect(described_class.new(%w[solo nope moon]).run).to eq(1) }
      .to output('').to_stdout
      .and output("usage: nope is not a folder\n").to_stderr
  end

  it 'says a missing path with a slash is no file and returns 2' do
    expect { expect(described_class.new(%w[../global]).run).to eq(2) }
      .to output('').to_stdout
      .and output("no file ../global\n").to_stderr
  end

  it 'says a missing markdown file is no file and returns 2' do
    expect { expect(described_class.new(%w[nothere.md]).run).to eq(2) }
      .to output('').to_stdout
      .and output("no file nothere.md\n").to_stderr
  end

  it 'names each missing file and lints none of the others' do
    put_file(dir, 'CLAUDE.md', "# Moon\n\n* moon\n")
    words = %w[CLAUDE.md nope.md nothere.md]
    expect { expect(described_class.new(words).run).to eq(2) }
      .to output('').to_stdout
      .and output("no file nope.md\nno file nothere.md\n").to_stderr
  end

  it 'checks a SKILL.md and a CLAUDE.md given as two words and returns 1' do
    put_file(dir, 'CLAUDE.md', "- one\n")
    put_file(dir, 'SKILL.md', "x\n")
    out = "SKILL.md:1 description missing\n" \
          "SKILL.md:1 name missing\n"
    expect(run('CLAUDE.md', 'SKILL.md')).to eq([1, out, ''])
  end

  it 'checks the SKILL.md of a folder and returns 1' do
    put_file(dir, 'mars/SKILL.md', "x\n")
    out = "mars/SKILL.md:1 description missing\n" \
          "mars/SKILL.md:1 name missing\n"
    expect { expect(described_class.new(%w[mars]).run).to eq(1) }
      .to output(out).to_stdout
  end

  it 'checks an agent given as its file name from its own folder' do
    put_file(dir, 'agents/mars.md', "---\ndescription: Fixture.\n---\n")
    Dir.chdir(File.join(dir, 'agents')) do
      expect { expect(described_class.new(%w[mars.md]).run).to eq(1) }
        .to output("mars.md:1 name missing\n").to_stdout
    end
  end

  it 'checks the agents of its own agents folder given as a dot' do
    put_file(dir, 'agents/mars.md', "---\ndescription: Fixture.\n---\n")
    Dir.chdir(File.join(dir, 'agents')) do
      expect { expect(described_class.new(%w[.]).run).to eq(1) }
        .to output("mars.md:1 name missing\n").to_stdout
    end
  end

  it 'prints the usage to stderr and returns 1 with no word' do
    expect { expect(described_class.new([]).run).to eq(1) }
      .to output('').to_stdout
      .and output(usage).to_stderr
  end

  it 'refuses a path after global and checks nothing, returns 1' do
    expect { expect(described_class.new(%w[global x.md], home).run).to eq(1) }
      .to output('').to_stdout
      .and output("usage: global takes no path\n").to_stderr
  end

  it 'refuses an empty path after global and returns 1' do
    expect { expect(described_class.new(['global', ''], home).run).to eq(1) }
      .to output('').to_stdout
      .and output("usage: global takes no path\n").to_stderr
  end

  it 'refuses a word after pr and returns 1' do
    expect { expect(described_class.new(%w[pr main]).run).to eq(1) }
      .to output('').to_stdout
      .and output("usage: pr takes no word\n").to_stderr
  end

  it 'has templates other than global, pr and local' do
    expect(names - %w[global pr local]).not_to be_empty
  end

  it 'names each other template as not run' do
    (names - %w[global pr local]).each do |name|
      expect(run(name)).to eq([1, '', "eli does not run \"#{name}\"\n"])
    end
  end

  it 'prints the global lines of the home and returns 1' do
    put_file(home, '.claude/CLAUDE.md', "x\n" * 201)
    expect { expect(described_class.new(%w[global], home).run).to eq(1) }
      .to output("~/.claude/CLAUDE.md:201 lines 201 > 200\n").to_stdout
  end

  it 'prints nothing and returns 0 when global is clean' do
    put_file(home, '.claude/CLAUDE.md', "# Moon\n")
    expect { expect(described_class.new(%w[global], home).run).to eq(0) }
      .to output('').to_stdout
  end

  it 'names each tag of the global config on stderr and returns 2' do
    put_file(home, '.claude/CLAUDE.md', "# Moon\n")
    put_file(home, '.claude/.eli.yml', "x: !foo 1\ny: !!binary /w==\n")
    expect { expect(described_class.new(%w[global], home).run).to eq(2) }
      .to output('').to_stdout
      .and output(tag('!foo') + tag('!!binary')).to_stderr
  end

  it 'prints a missing global CLAUDE.md to stderr and returns 2' do
    expect { expect(described_class.new(%w[global], home).run).to eq(2) }
      .to output('').to_stdout
      .and output("no ~/.claude/CLAUDE.md\n").to_stderr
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
    name = 'CLAUDE.local.café.md'
    put_file(dir, name, "## Rules\n- cukes: write it\n## Locals\n")
    expect(under_c('local', name))
      .to eq(fork_rows(name, 1, 3))
  end
end
