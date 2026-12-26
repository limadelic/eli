require 'fileutils'
require 'stringio'
require 'tmpdir'

RSpec.describe Eli::Local::Run do
  def run(argv, dir)
    out = StringIO.new
    err = StringIO.new
    code = Dir.chdir(dir) { described_class.new(argv, out:, err:).code }
    [code, out.string, err.string]
  end

  def tmp
    Dir.mktmpdir { |dir| yield File.realpath(dir) }
  end

  def put(dir, name, text)
    path = File.join(dir, name)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
    path
  end

  def keyed(file, line)
    "#{file}:#{line} local/keyed must be \"- <key>: <words>\"\n"
  end

  def clean(dir)
    "#{dir}/CLAUDE.local.md is clean\n"
  end

  def need(dir, mode, line)
    "#{dir}/CLAUDE.local.md:#{line} local/#{mode} needs a #{mode} line, " \
      "add \"- #{mode}: <words>\" to \"## Rules\"\n"
  end

  def needs_role
    "CLAUDE.local.md:2 local/role a role line needs eli local role\n"
  end

  def nohuman(dir)
    "#{dir}/CLAUDE.local.mars.md:5 local/nohuman " \
      "names the human, cut the name\n"
  end

  def missing(dir)
    "no file #{dir}/CLAUDE.local.mars.md\n"
  end

  def offense
    '.eli.yml sections: invalid value "off"'
  end

  def solo_fault
    '.eli.yml patterns: solo.local must have {name} one time'
  end

  def allkinds
    File.expand_path('../../../features/support/fixtures/allkinds', __dir__)
  end

  def bullet
    "CLAUDE.local.md:3 bullet * must be -\n"
  end

  def branches
    "branches: [sol]\nglobal:\n  lines: 1\n" \
      "patterns:\n  duo:\n    claude: CLAUDE.md\n"
  end

  def plan_hit(dir)
    "#{dir}/CLAUDE.local.mars.md:4 local/plans nul has no file " \
      "plans/mars/a\\0b.md\n"
  end

  def order(dir)
    run(%w[sol.md mars.md], dir)[1].scan(/^\S+/)
  end

  def sub_run(dir)
    run(['CLAUDE.local.md'], File.join(dir, 'sub'))
  end

  it 'prints the hits of a named file and returns 1' do
    tmp do |dir|
      put(dir, 'notes.md', "## Rules\n- mars moon\n")
      expect(run(['notes.md'], dir)).to eq([1, keyed('notes.md', 2), ''])
    end
  end

  it 'prints a bullet hit on stdout and returns 1' do
    tmp do |dir|
      put(dir, 'CLAUDE.local.md', "## Rules\n\n* moon: main lane\n")
      expect(run(['CLAUDE.local.md'], dir))
        .to eq([1, "CLAUDE.local.md:3 bullet * must be -\n", ''])
    end
  end

  it 'reports an unreadable file on stderr and returns 2' do
    tmp do |dir|
      File.chmod(0o000, put(dir, 'notes.md', "- moon: main lane\n"))
      expect(run(['notes.md'], dir))
        .to eq([2, '', "notes.md cannot be read\n"])
    end
  end

  it 'reports a UTF-16 file as not UTF-8 on stderr and returns 2' do
    tmp do |dir|
      put(dir, 'notes.md', "\uFEFF- moon: main lane\n".encode('UTF-16LE'))
      expect(run(['notes.md'], dir))
        .to eq([2, '', "notes.md is not UTF-8\n"])
    end
  end

  it 'says the file is clean and returns 0 with no file given' do
    tmp do |dir|
      put(dir, 'CLAUDE.local.md', "## Rules\n- mars: moon\n")
      expect(run([], dir)).to eq([0, clean(dir), ''])
    end
  end

  it 'checks the role of the local with no file given' do
    tmp do |dir|
      put(dir, 'CLAUDE.local.md', "## Rules\n- mars: moon\n")
      expect(run(['role'], dir)).to eq([1, need(dir, 'role', 1), ''])
    end
  end

  it 'says the role line is there with no file given' do
    tmp do |dir|
      put(dir, 'CLAUDE.local.md', "## Rules\n- role: core\n")
      expect(run(['role'], dir)).to eq([0, clean(dir), ''])
    end
  end

  it 'checks the gig of the local with no file given' do
    tmp do |dir|
      put(dir, 'CLAUDE.local.md', "## Rules\n- mars: moon\n")
      expect(run(['gig'], dir)).to eq([1, need(dir, 'gig', 1), ''])
    end
  end

  it 'says the gig line is there with no file given' do
    tmp do |dir|
      put(dir, 'CLAUDE.local.md', "## Rules\n- gig: solo\n")
      expect(run(['gig'], dir)).to eq([0, clean(dir), ''])
    end
  end

  it 'reports a missing local for role with no file given' do
    tmp do |dir|
      expect(run(['role'], dir))
        .to eq([2, '', "no file #{dir}/CLAUDE.local.md\n"])
    end
  end

  it 'reports a missing local for gig with no file given' do
    tmp do |dir|
      expect(run(['gig'], dir))
        .to eq([2, '', "no file #{dir}/CLAUDE.local.md\n"])
    end
  end

  it 'says a role line needs the role run in a gig run of a file' do
    tmp do |dir|
      put(dir, 'CLAUDE.local.md', "## Rules\n- role: core\n- gig: solo\n")
      expect(run(%w[gig CLAUDE.local.md], dir)).to eq([1, needs_role, ''])
    end
  end

  it 'says a role line needs the role run in a plain run' do
    tmp do |dir|
      put(dir, 'CLAUDE.local.md', "## Rules\n- role: core\n")
      expect(run(['CLAUDE.local.md'], dir)).to eq([1, needs_role, ''])
    end
  end

  it 'leaves a folder with the name of a local out' do
    tmp do |dir|
      put(dir, 'CLAUDE.local.md/notes.md', "- moon: main lane\n")
      expect(run([], dir)).to eq([2, '', "no file #{dir}/CLAUDE.local.md\n"])
    end
  end

  it 'reports a missing file on stderr and returns 2' do
    tmp do |dir|
      expect(run(['nope.md'], dir)).to eq([2, '', "no file nope.md\n"])
    end
  end

  it 'reports a missing file beside a finding and returns 2' do
    tmp do |dir|
      put(dir, 'CLAUDE.local.md', "## Rules\n- mars moon\n")
      expect(run(%w[nope.md CLAUDE.local.md], dir))
        .to eq([2, keyed('CLAUDE.local.md', 2), "no file nope.md\n"])
    end
  end

  it 'says no file for a folder with no local and returns 2' do
    tmp do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      expect(run(['moon'], dir))
        .to eq([2, '', "no file moon/CLAUDE.local.md\n"])
    end
  end

  it 'says no file for a folder with only a clean CLAUDE.md and returns 2' do
    tmp do |dir|
      put(dir, 'moon/CLAUDE.md', "# Moon\n")
      expect(run(['moon'], dir))
        .to eq([2, '', "no file moon/CLAUDE.local.md\n"])
    end
  end

  it 'says no file for a folder with only a clean SKILL.md and returns 2' do
    tmp do |dir|
      put(dir, 'moon/SKILL.md', "---\nname: moon\n---\n## Steps\n- mars\n")
      expect(run(['moon'], dir))
        .to eq([2, '', "no file moon/CLAUDE.local.md\n"])
    end
  end

  it 'checks only the local of a folder with other lintable files' do
    expect(run(['mars'], allkinds))
      .to eq([1, keyed('mars/CLAUDE.local.md', 5), ''])
  end

  it 'says no file for a folder with only a local backup and returns 2' do
    tmp do |dir|
      put(dir, 'moon/CLAUDE.local.md.bak', "## Rules\n- mars\n")
      expect(run(['moon'], dir))
        .to eq([2, '', "no file moon/CLAUDE.local.md\n"])
    end
  end

  it 'prints the findings of a folder beside an empty one' do
    tmp do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      put(dir, 'mars/CLAUDE.local.md', "## Rules\n- mars\n")
      expect(run(%w[moon mars], dir)[1]).to eq(keyed('mars/CLAUDE.local.md', 2))
    end
  end

  it 'reports the empty folder beside a finding on stderr' do
    tmp do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      put(dir, 'mars/CLAUDE.local.md', "## Rules\n- mars\n")
      expect(run(%w[moon mars], dir)[2]).to eq("no file moon/CLAUDE.local.md\n")
    end
  end

  it 'gives one slash for a folder typed with a slash' do
    tmp do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      expect(run(['moon/'], dir))
        .to eq([2, '', "no file moon/CLAUDE.local.md\n"])
    end
  end

  it 'holds a folder with only a fork local' do
    tmp do |dir|
      text = "## Riley\n- \"Get eli local done.\"\n\n## Rules\n- mars: moon\n"
      put(dir, 'moon/CLAUDE.local.mars.md', text)
      expect(run(['moon'], dir)).to eq([0, '', ''])
    end
  end

  it 'reports a missing fork on stderr and returns 2' do
    tmp do |dir|
      expect(run(%w[fork mars], dir)).to eq([2, '', missing(dir)])
    end
  end

  it 'checks a fork with its name' do
    tmp do |dir|
      text = "## Riley\n- \"Done.\"\n\n## Rules\n- mars: the human asked\n"
      put(dir, 'CLAUDE.local.mars.md', text)
      expect(run(%w[fork mars], dir)[1]).to eq(nohuman(dir))
    end
  end

  it 'walks a folder for its lintable files' do
    tmp do |dir|
      put(dir, 'fork/CLAUDE.local.md', "## Rules\n- mars\n")
      expect(run(['./fork'], dir)[1])
        .to eq(keyed('./fork/CLAUDE.local.md', 2))
    end
  end

  it 'prints the hits of a path in a folder as it is given' do
    tmp do |dir|
      put(dir, 'short/SKILL.md', "## Rules\n- no key\n")
      expect(run(['short/SKILL.md'], dir)[1])
        .to eq(keyed('short/SKILL.md', 2))
    end
  end

  it 'prints the hits of an absolute path as absolute' do
    tmp do |dir|
      file = put(dir, 'notes.md', "## Rules\n- mars moon\n")
      expect(run([file], dir)[1]).to eq(keyed(file, 2))
    end
  end

  it 'shows a null byte in a plan path as \0' do
    tmp do |dir|
      text = "## Riley\n- \"Cut it.\"\n## Plans\n- nul: plans/mars/a\0b.md\n"
      put(dir, 'CLAUDE.local.mars.md', text)
      expect(run(%w[fork mars], dir)[1]).to eq(plan_hit(dir))
    end
  end

  it 'sorts the hits by file, then by line' do
    tmp do |dir|
      put(dir, 'mars.md', "## Rules\n- mars moon\n\n* moon: main lane\n")
      put(dir, 'sol.md', "## Rules\n* moon: main lane\n")
      expect(order(dir)).to eq(%w[mars.md:2 mars.md:4 sol.md:2])
    end
  end

  it 'raises an error for a broken .eli.yml' do
    tmp do |dir|
      put(dir, '.eli.yml', "a: [\n")
      expect { run([], dir) }
        .to raise_error(Eli::Error, '.eli.yml does not parse')
    end
  end

  it 'names an invalid value in .eli.yml and lints nothing' do
    tmp do |dir|
      put(dir, '.eli.yml', "sections: off\n")
      expect { run([], dir) }.to raise_error(Eli::Error, offense)
    end
  end

  it 'names a pattern local with no {name} and lints nothing' do
    tmp do |dir|
      put(dir, '.eli.yml', "patterns:\n  solo:\n    local: CLAUDE.local.md\n")
      expect { run([], dir) }.to raise_error(Eli::Error, solo_fault)
    end
  end

  it 'names a .eli.yml that does not parse and lints nothing' do
    tmp do |dir|
      put(dir, '.eli.yml', "sections: [\n")
      expect { run([], dir) }
        .to raise_error(Eli::Error, '.eli.yml does not parse')
    end
  end

  it 'names a .eli.yml that is a list and lints nothing' do
    tmp do |dir|
      put(dir, '.eli.yml', "- sol\n")
      expect { run([], dir) }
        .to raise_error(Eli::Error, '.eli.yml is not a map')
    end
  end

  it 'names a .eli.yml fault for solo too' do
    tmp do |dir|
      put(dir, '.eli.yml', "sections: off\n")
      expect { run(%w[solo mars], dir) }.to raise_error(Eli::Error, offense)
    end
  end

  it 'names a parent .eli.yml fault with its full path outside home' do
    tmp do |dir|
      put(dir, '.eli.yml', "sections: off\n")
      put(dir, 'sub/.keep', '')
      expect { sub_run(dir) }.to raise_error(Eli::Error, "#{dir}/#{offense}")
    end
  end

  it 'lints a file with branches, global and patterns' do
    tmp do |dir|
      put(dir, '.eli.yml', branches)
      put(dir, 'CLAUDE.local.md', "## Rules\n\n* moon: main lane\n")
      expect(run(['CLAUDE.local.md'], dir)).to eq([1, bullet, ''])
    end
  end
end
