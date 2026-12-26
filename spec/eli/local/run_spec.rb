require 'fileutils'
require 'stringio'
require 'tmpdir'

RSpec.describe Eli::Local::Run do
  around do |example|
    Dir.mktmpdir { |dir| Dir.chdir(File.realpath(dir)) { example.run } }
  end

  def dir = Dir.pwd

  def run(argv)
    out = StringIO.new
    err = StringIO.new
    code = described_class.new(argv, out:, err:).code
    [code, out.string, err.string]
  end

  def put(name, text)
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

  def needs_role(file, line)
    "#{file}:#{line} local/role a role line needs eli local role\n"
  end

  def nohuman(file, line)
    "#{file}:#{line} local/nohuman " \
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

  def bullet(file, line)
    "#{file}:#{line} bullet * must be -\n"
  end

  def plan_hit(file, line)
    "#{file}:#{line} local/plans nul has no file " \
      "plans/mars/a\\0b.md\n"
  end

  it 'prints the hits of a named file and returns 1' do
    put('notes.md', "## Rules\n- mars moon\n")
    expect(run(['notes.md'])).to eq([1, keyed('notes.md', 2), ''])
  end

  it 'prints a bullet hit on stdout and returns 1' do
    put('CLAUDE.local.md', "## Rules\n\n* moon: main lane\n")
    expect(run(['CLAUDE.local.md']))
      .to eq([1, bullet('CLAUDE.local.md', 3), ''])
  end

  it 'reports an unreadable file on stderr and returns 2' do
    path = put('CLAUDE.local.md', "## Rules\n\n- moon: main lane\n")
    File.chmod(0o000, path)
    expect(run(['CLAUDE.local.md']))
      .to eq([2, '', "CLAUDE.local.md cannot be read\n"])
  end

  it 'reports a UTF-16 file as not UTF-8 on stderr and returns 2' do
    text = "\uFEFF## Rules\n\n- moon: main lane\n".encode('UTF-16LE')
    put('CLAUDE.local.md', text)
    expect(run(['CLAUDE.local.md']))
      .to eq([2, '', "CLAUDE.local.md is not UTF-8\n"])
  end

  it 'says the file is clean and returns 0 with no file given' do
    put('CLAUDE.local.md', "## Rules\n- mars: moon\n")
    expect(run([])).to eq([0, clean(dir), ''])
  end

  it 'checks the role of the local with no file given' do
    put('CLAUDE.local.md', "## Rules\n- mars: moon\n")
    expect(run(['role'])).to eq([1, need(dir, 'role', 1), ''])
  end

  it 'says the role line is there with no file given' do
    put('CLAUDE.local.md', "## Rules\n- role: core\n")
    expect(run(['role'])).to eq([0, clean(dir), ''])
  end

  it 'checks the gig of the local with no file given' do
    put('CLAUDE.local.md', "## Rules\n- mars: moon\n")
    expect(run(['gig'])).to eq([1, need(dir, 'gig', 1), ''])
  end

  it 'says the gig line is there with no file given' do
    put('CLAUDE.local.md', "## Rules\n- gig: solo\n")
    expect(run(['gig'])).to eq([0, clean(dir), ''])
  end

  it 'reports a missing local for role with no file given' do
    expect(run(['role']))
      .to eq([2, '', "no file #{dir}/CLAUDE.local.md\n"])
  end

  it 'reports a missing local for gig with no file given' do
    expect(run(['gig']))
      .to eq([2, '', "no file #{dir}/CLAUDE.local.md\n"])
  end

  it 'says a role line needs the role run in a gig run of a file' do
    put('CLAUDE.local.md', "## Rules\n- role: core\n- gig: solo\n")
    expect(run(%w[gig CLAUDE.local.md]))
      .to eq([1, needs_role('CLAUDE.local.md', 2), ''])
  end

  it 'says a role line needs the role run in a plain run' do
    put('CLAUDE.local.md', "## Rules\n- role: core\n")
    expect(run(['CLAUDE.local.md']))
      .to eq([1, needs_role('CLAUDE.local.md', 2), ''])
  end

  it 'leaves a folder with the name of a local out' do
    put('CLAUDE.local.md/notes.md', "- moon: main lane\n")
    expect(run([]))
      .to eq([2, '', "no file #{dir}/CLAUDE.local.md\n"])
  end

  it 'reports a missing file on stderr and returns 2' do
    expect(run(['nope.md'])).to eq([2, '', "no file nope.md\n"])
  end

  it 'reports a missing file beside a finding and returns 2' do
    put('CLAUDE.local.md', "## Rules\n- mars moon\n")
    expect(run(%w[nope.md CLAUDE.local.md]))
      .to eq([2, keyed('CLAUDE.local.md', 2), "no file nope.md\n"])
  end

  it 'says no file for a folder with no local and returns 2' do
    Dir.mkdir(File.join(dir, 'moon'))
    expect(run(['moon']))
      .to eq([2, '', "no file moon/CLAUDE.local.md\n"])
  end

  it 'says no file for a folder with only a clean CLAUDE.md and returns 2' do
    put('moon/CLAUDE.md', "# Moon\n")
    expect(run(['moon']))
      .to eq([2, '', "no file moon/CLAUDE.local.md\n"])
  end

  it 'says no file for a folder with only a clean SKILL.md and returns 2' do
    text = "---\nname: moon\n---\n# Moon\n\n## Steps\n- mars: moon\n"
    put('moon/SKILL.md', text)
    expect(run(['moon']))
      .to eq([2, '', "no file moon/CLAUDE.local.md\n"])
  end

  it 'checks only the local of a folder with other lintable files' do
    expect(Dir.chdir(allkinds) { run(['mars']) })
      .to eq([1, keyed('mars/CLAUDE.local.md', 5), ''])
  end

  it 'says no file for a folder with only a local backup and returns 2' do
    put('moon/CLAUDE.local.md.bak', "## Rules\n- mars moon\n")
    expect(run(['moon']))
      .to eq([2, '', "no file moon/CLAUDE.local.md\n"])
  end

  it 'prints the findings of a folder beside an empty one and returns 2' do
    Dir.mkdir(File.join(dir, 'moon'))
    put('mars/CLAUDE.local.md', "## Rules\n- mars moon\n")
    hit = keyed('mars/CLAUDE.local.md', 2)
    expect(run(%w[moon mars]))
      .to eq([2, hit, "no file moon/CLAUDE.local.md\n"])
  end

  it 'gives one slash for a folder typed with a slash' do
    Dir.mkdir(File.join(dir, 'moon'))
    expect(run(['moon/']))
      .to eq([2, '', "no file moon/CLAUDE.local.md\n"])
  end

  it 'holds a folder with only a fork local' do
    text = "## Riley\n- \"Get eli local done.\"\n\n## Rules\n- mars: moon\n"
    put('moon/CLAUDE.local.mars.md', text)
    expect(run(['moon'])).to eq([0, '', ''])
  end

  it 'reports a missing fork on stderr and returns 2' do
    expect(run(%w[fork mars])).to eq([2, '', missing(dir)])
  end

  it 'checks a fork with its name' do
    text = "## Riley\n- \"Done.\"\n\n## Rules\n- mars: the human asked\n"
    put('CLAUDE.local.mars.md', text)
    expect(run(%w[fork mars])[1])
      .to eq(nohuman("#{dir}/CLAUDE.local.mars.md", 5))
  end

  it 'walks a folder for its lintable files' do
    put('fork/CLAUDE.local.md', "## Rules\n- mars moon\n")
    expect(run(['./fork'])[1])
      .to eq(keyed('./fork/CLAUDE.local.md', 2))
  end

  it 'prints the hits of a path in a folder as it is given' do
    put('short/SKILL.md', "## Rules\n- no key\n")
    expect(run(['short/SKILL.md'])[1])
      .to eq(keyed('short/SKILL.md', 2))
  end

  it 'prints the hits of an absolute path as absolute' do
    file = put('notes.md', "## Rules\n- mars moon\n")
    expect(run([file])[1]).to eq(keyed(file, 2))
  end

  it 'shows a null byte in a plan path as \0' do
    text = "## Riley\n- \"Cut it.\"\n## Plans\n- nul: plans/mars/a\0b.md\n"
    put('CLAUDE.local.mars.md', text)
    expect(run(%w[fork mars])[1])
      .to eq(plan_hit("#{dir}/CLAUDE.local.mars.md", 4))
  end

  it 'sorts the hits by file, then by line' do
    text = "## Rules\n- mars moon\n#{"\n" * 7}* moon: main lane\n"
    %w[mars.md sol.md].each { |name| put(name, text) }
    mars = [keyed('mars.md', 2), bullet('mars.md', 10)]
    sol = [keyed('sol.md', 2), bullet('sol.md', 10)]
    expect(run(%w[sol.md mars.md])[1].lines).to eq(mars + sol)
  end

  it 'raises an error for a broken .eli.yml' do
    put('.eli.yml', "a: [\n")
    expect { run([]) }
      .to raise_error(Eli::Error, '.eli.yml does not parse')
  end

  it 'names an invalid value in .eli.yml and lints nothing' do
    put('.eli.yml', "sections: off\n")
    put('CLAUDE.local.md', "## Rules\n* moon: main lane\n")
    expect { run([]) }.to raise_error(Eli::Error, offense)
  end

  it 'names a pattern local with no {name} and lints nothing' do
    put('.eli.yml', "patterns:\n  solo:\n    local: CLAUDE.local.md\n")
    put('CLAUDE.local.md', "## Rules\n* moon: main lane\n")
    expect { run([]) }.to raise_error(Eli::Error, solo_fault)
  end

  it 'names a .eli.yml that does not parse and lints nothing' do
    put('.eli.yml', "sections: [\n")
    put('CLAUDE.local.md', "## Rules\n* moon: main lane\n")
    expect { run([]) }
      .to raise_error(Eli::Error, '.eli.yml does not parse')
  end

  it 'names a .eli.yml that is a list and lints nothing' do
    put('.eli.yml', "- sol\n")
    put('CLAUDE.local.md', "## Rules\n* moon: main lane\n")
    expect { run([]) }
      .to raise_error(Eli::Error, '.eli.yml is not a map')
  end

  it 'names a .eli.yml fault for solo too' do
    put('.eli.yml', "sections: off\n")
    put('CLAUDE.local.md', "## Rules\n* moon: main lane\n")
    expect { run(%w[solo mars]) }.to raise_error(Eli::Error, offense)
  end

  it 'names a parent .eli.yml fault with its full path outside home' do
    put('.eli.yml', "sections: off\n")
    put('CLAUDE.local.md', "## Rules\n* moon: main lane\n")
    put('sub/.keep', '')
    expect { Dir.chdir('sub') { run(['CLAUDE.local.md']) } }
      .to raise_error(Eli::Error, "#{dir}/#{offense}")
  end

  it 'lints a file with branches in .eli.yml' do
    put('.eli.yml', "branches: [sol]\n")
    put('CLAUDE.local.md', "## Rules\n\n* moon: main lane\n")
    expect(run(['CLAUDE.local.md']))
      .to eq([1, bullet('CLAUDE.local.md', 3), ''])
  end

  it 'lints a file with global in .eli.yml' do
    put('.eli.yml', "global:\n  lines: 1\n")
    put('CLAUDE.local.md', "## Rules\n\n* moon: main lane\n")
    expect(run(['CLAUDE.local.md']))
      .to eq([1, bullet('CLAUDE.local.md', 3), ''])
  end

  it 'lints a file with patterns in .eli.yml' do
    put('.eli.yml', "patterns:\n  duo:\n    claude: CLAUDE.md\n")
    put('CLAUDE.local.md', "## Rules\n\n* moon: main lane\n")
    expect(run(['CLAUDE.local.md']))
      .to eq([1, bullet('CLAUDE.local.md', 3), ''])
  end
end
