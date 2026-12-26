RSpec.describe Eli::Local::Run do
  let(:out) { StringIO.new }
  let(:err) { StringIO.new }
  let(:walk) { Object.new }

  before do
    stub(Eli::Settings::Stack).new { stub!.check { 0 } }
    stub(Eli::Local::Order).memo do
      Hash.new(0).merge('sol.md' => 0, 'mars.md' => 1)
    end
    stub(Eli::Local::Walk).new { walk }
    lay('notes.md', hit(2, 'local/keyed', 'x'))
    lay('/sol/a.md', hit(2, 'local/keyed', 'x'))
    lay('CLAUDE.local.md', hit(3, 'bullet', 'x'))
    lay('short/SKILL.md', hit(2, 'local/keyed', 'x'))
    lay('/moon/notes.md', hit(2, 'local/keyed', 'x'))
    lay('lines.md', hit(5, 'bullet', 'y'), hit(2, 'local/keyed', 'x'))
    lay('mars.md', hit(2, 'local/keyed', 'x'))
    lay('sol.md', hit(2, 'local/keyed', 'x'))
    lay('nul.md', hit(4, 'local/nul', "a\0b"))
    lay('/moon/CLAUDE.local.md')
    lay('/moon/CLAUDE.local.md', mode: 'role')
    lay('/moon/CLAUDE.local.md', mode: 'gig')
    lay('/r/CLAUDE.local.md', hit(1, 'local/role', 'needs role'), mode: 'role')
    lay('/g/CLAUDE.local.md', hit(1, 'local/gig', 'needs gig'), mode: 'gig')
    lay('/moon/CLAUDE.local.mars.md', hit(5, 'local/nohuman', 'x'))
    lay('silent/CLAUDE.local.mars.md')
    lay('beside/CLAUDE.local.md', hit(2, 'local/keyed', 'x'))
    lay('sun/CLAUDE.local.md', hit(2, 'bullet', 'x'))
    lay('locked.md', open: false)
    ask('wide.md', open: true)
    stub(walk).targets(['wide.md']) { ['wide.md'] }
    stub(Eli::Utf8).read('wide.md') { raise Eli::Wide }
    gone('nope.md')
    gone('CLAUDE.local.md/')
    gone('/moon/CLAUDE.local.nope.md')
    gone('/bare/CLAUDE.local.md')
    shelf('/shelf/CLAUDE.local.md')
    shelf('dry')
    shelf('slash/')
    shelf('bak', 'bak/CLAUDE.local.md.bak')
    shelf('claude', 'claude/CLAUDE.md')
    shelf('skill', 'skill/SKILL.md')
    shelf('silent', 'silent/CLAUDE.local.mars.md')
    shelf('beside', 'beside/CLAUDE.local.md', 'beside/SKILL.md')
    shelf('sun', 'sun/CLAUDE.local.md')
  end

  def run(*argv, dir: '/moon')
    code = described_class.new(argv, dir, out:, err:).code
    [code, out.string, err.string]
  end

  def hit(line, id, text) = Eli::Local::Hit.new(line:, id:, text:)

  def lay(path, *hits, mode: nil, open: true)
    ask(path, open:)
    scan_text(path, hits, mode:)
  end

  def ask(path, open:)
    stub(File).directory?(path) { false }
    stub(File).exist?(path) { true }
    stub(Eli::Local::Walk).open?(path) { open }
  end

  def scan_text(path, hits, mode:)
    text = "text of #{path}"
    stub(Eli::Utf8).read(path) { text }
    stub(Eli::Local::Scan).new(text, file: path, mode:) { stub!.hits { hits } }
    stub(walk).targets([path]) { [path] }
  end

  def shelf(path, *found)
    stub(File).directory?(path) { true }
    stub(File).exist?(path) { true }
    stub(walk).targets([path]) { found }
    found.each { |file| stub(File).directory?(file) { false } }
  end

  def gone(path)
    stub(File).directory?(path) { false }
    stub(File).exist?(path) { false }
  end

  {
    'a named file' => [%w[notes.md], "notes.md:2 local/keyed x\n"],
    'an absolute path' => [%w[/sol/a.md], "/sol/a.md:2 local/keyed x\n"],
    'a bullet' => [%w[CLAUDE.local.md], "CLAUDE.local.md:3 bullet x\n"],
    'a SKILL.md path' =>
      [%w[short/SKILL.md], "short/SKILL.md:2 local/keyed x\n"],
    'a path in a folder' =>
      [%w[/moon/notes.md], "/moon/notes.md:2 local/keyed x\n"]
  }.each do |name, (argv, out)|
    it "prints the hits of #{name}" do
      expect(run(*argv)).to eq([1, out, ''])
    end
  end

  {
    'a bare local' => [[], "/moon/CLAUDE.local.md is clean\n"],
    'a bare role' => [%w[role], "/moon/CLAUDE.local.md is clean\n"],
    'a bare gig' => [%w[gig], "/moon/CLAUDE.local.md is clean\n"],
    'a silent folder with only a fork local' => [%w[silent], '']
  }.each do |name, (argv, out)|
    it "is clean for #{name} and returns 0" do
      expect(run(*argv)).to eq([0, out, ''])
    end
  end

  {
    'a missing path' => [%w[nope.md], "no file nope.md\n"],
    'a missing path with a slash' =>
      [%w[CLAUDE.local.md/], "no file CLAUDE.local.md/\n"],
    'a missing fork' => [%w[fork nope], "no file /moon/CLAUDE.local.nope.md\n"],
    'a missing bare local' => [[], "no file /bare/CLAUDE.local.md\n", '/bare'],
    'a missing bare role' =>
      [%w[role], "no file /bare/CLAUDE.local.md\n", '/bare'],
    'a missing bare gig' =>
      [%w[gig], "no file /bare/CLAUDE.local.md\n", '/bare'],
    'a folder named like a local' =>
      [[], "no file /shelf/CLAUDE.local.md\n", '/shelf'],
    'an empty folder' => [%w[dry], "no file dry/CLAUDE.local.md\n"],
    'a slash folder' => [%w[slash/], "no file slash/CLAUDE.local.md\n"],
    'a folder with only a .bak' => [%w[bak], "no file bak/CLAUDE.local.md\n"],
    'a folder with only a CLAUDE.md' =>
      [%w[claude], "no file claude/CLAUDE.local.md\n"],
    'a folder with only a SKILL.md' =>
      [%w[skill], "no file skill/CLAUDE.local.md\n"]
  }.each do |name, (argv, out, dir)|
    it "reports no file for #{name} on stderr and returns 2" do
      expect(run(*argv, dir: dir || '/moon')).to eq([2, '', out])
    end
  end

  {
    'a file that cannot be read' =>
      [%w[locked.md], "locked.md cannot be read\n"],
    'a file that is not UTF-8' => [%w[wide.md], "wide.md is not UTF-8\n"]
  }.each do |name, (argv, out)|
    it "reports #{name} on stderr and returns 2" do
      expect(run(*argv)).to eq([2, '', out])
    end
  end

  it 'prints the hits in line order' do
    expect(run('lines.md'))
      .to eq([1, "lines.md:2 local/keyed x\nlines.md:5 bullet y\n", ''])
  end

  it 'prints the need line of a bare role and returns 1' do
    expect(run('role', dir: '/r'))
      .to eq([1, "/r/CLAUDE.local.md:1 local/role needs role\n", ''])
  end

  it 'prints the need line of a bare gig and returns 1' do
    expect(run('gig', dir: '/g'))
      .to eq([1, "/g/CLAUDE.local.md:1 local/gig needs gig\n", ''])
  end

  it 'checks the fork file with its name and text' do
    expect(run('fork', 'mars'))
      .to eq([1, "/moon/CLAUDE.local.mars.md:5 local/nohuman x\n", ''])
  end

  it 'shows the null byte as \0' do
    expect(run('nul.md')).to eq([1, "nul.md:4 local/nul a\\0b\n", ''])
  end

  it 'prints the hit and reports the missing file' do
    expect(run('nope.md', 'CLAUDE.local.md'))
      .to eq([2, "CLAUDE.local.md:3 bullet x\n", "no file nope.md\n"])
  end

  it 'prints the hit of a folder beside an empty one' do
    expect(run('dry', 'sun'))
      .to eq(
        [2, "sun/CLAUDE.local.md:2 bullet x\n", "no file dry/CLAUDE.local.md\n"]
      )
  end

  it 'sorts the hits by the order of the file, then by line' do
    expect(run('mars.md', 'sol.md'))
      .to eq([1, "sol.md:2 local/keyed x\nmars.md:2 local/keyed x\n", ''])
  end

  it 'drops the SKILL.md and checks the local beside it' do
    expect(run('beside'))
      .to eq([1, "beside/CLAUDE.local.md:2 local/keyed x\n", ''])
  end

  context 'with a config fault' do
    before do
      stub(Eli::Settings::Stack).new('/fault') do
        stub!.check { raise Eli::Error, '.eli.yml does not parse' }
      end
      dont_allow(Eli::Local::Scan).new
    end

    it 'stops with the fault and lints nothing' do
      expect { run('notes.md', dir: '/fault') }
        .to raise_error(Eli::Error, '.eli.yml does not parse')
    end
  end
end
