require 'fileutils'
require 'tmpdir'

RSpec.describe Eli::Local::Checks::Plans do
  around do |example|
    Dir.mktmpdir do |tmp|
      Dir.chdir(File.realpath(tmp)) { example.run }
    end
  end

  def dir = Dir.pwd
  def home = "#{dir}/home"

  def hits(text, file = 'CLAUDE.local.moon.md')
    Eli::Local::Scan.new(text, file:).hits.map(&:text)
  end

  def home_hits(text, file = "#{home}/mars/CLAUDE.local.moon.md")
    with_home { hits(text, file) }
  end

  def put(path, text = '')
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end

  def folder(path) = FileUtils.mkdir_p(path)

  def with_home
    was = ENV.fetch('HOME', nil)
    ENV['HOME'] = home
    yield
  ensure
    ENV['HOME'] = was
  end

  it 'keeps the slash of a path that names a folder' do
    put('plans/moon/ok.md')
    expect(hits("## Riley\n## Plans\n- d: plans/moon/\n"))
      .to eq(['d has no file plans/moon/'])
  end

  it 'keeps the slash of a path to a file' do
    put('plans/moon/ok.md')
    expect(hits("## Riley\n## Plans\n- a: plans/moon/ok.md/\n"))
      .to eq(['a has no file plans/moon/ok.md/'])
  end

  it 'flags a plan path that climbs out of the plans folder' do
    put('plans/sol/cut.md')
    text = "## Riley\n## Plans\n- cut: plans/moon/../sol/cut.md\n"
    expect(hits(text)).to eq(['cut is not in plans/moon/'])
  end

  it 'flags a relative plan path that leaves the folder to a file' do
    folder('plans/moon')
    put('x.md')
    text = "## Riley\n## Plans\n- cut: plans/moon/../../x.md\n"
    expect(hits(text)).to eq(['cut is not in plans/moon/'])
  end

  it 'flags a full plan path that leaves the folder to a file' do
    folder('plans/moon')
    put('x.md')
    text = "## Riley\n## Plans\n- cut: #{dir}/plans/moon/../../x.md\n"
    expect(hits(text, "#{dir}/CLAUDE.local.moon.md"))
      .to eq(['cut is not in plans/moon/'])
  end

  it 'flags a ~/ plan path that leaves the folder to a file' do
    folder('home/mars/plans/moon')
    put('home/mars/x.md')
    text = "## Riley\n## Plans\n- cut: ~/mars/plans/moon/../../x.md\n"
    expect(home_hits(text)).to eq(['cut is not in plans/moon/'])
  end

  it 'leaves a plan path with a .. that stays in the folder' do
    put('plans/moon/cut.md')
    text = "## Riley\n## Plans\n- cut: plans/moon/a/../cut.md\n"
    expect(hits(text)).to eq([])
  end

  it 'flags a plan path the file system cannot stat' do
    name = "#{'a' * 300}.md"
    msg = "d has no file plans/moon/#{name}"
    text = "## Riley\n## Plans\n- d: plans/moon/#{name}\n"
    expect(hits(text)).to eq(['over 200 characters, cut 117', msg])
  end

  it 'gives a fault for a plan path with a null byte' do
    folder('plans/moon')
    text = "## Riley\n## Plans\n- d: plans/moon/a\0b.md\n"
    expect(hits(text)).to eq(["d has no file plans/moon/a\0b.md"])
  end

  it 'keeps the plans folder of a dotted fork name' do
    put('plans/a.b/cut.md')
    text = "## Riley\n## Plans\n- cut: plans/a.b/cut.md\n"
    expect(hits(text, 'CLAUDE.local.a.b.md')).to eq([])
  end

  it 'leaves a mark with a plan file' do
    put('plans/moon/cut.md')
    text = "## Riley\n- \"Cut [cut].\"\n## Plans\n- cut: plans/moon/cut.md"
    expect(hits("#{text}\n")).to eq([])
  end

  it 'leaves a checkbox in the todo' do
    expect(hits("## Riley\n## Todo\n- [x] ship: it\n")).to eq([])
  end

  it 'leaves a link in the todo' do
    text = "## Riley\n## Todo\n- read: [cut](https://x.y/cut)\n"
    expect(hits(text)).to eq([])
  end

  it 'reads a plan beside the local from another folder' do
    put('mars/plans/moon/cut.md')
    text = "## Riley\n## Plans\n- cut: plans/moon/cut.md\n"
    expect(hits(text, 'mars/CLAUDE.local.moon.md')).to eq([])
  end

  it 'flags a plan that is missing beside the local' do
    folder('mars')
    text = "## Riley\n## Plans\n- cut: plans/moon/cut.md\n"
    expect(hits(text, 'mars/CLAUDE.local.moon.md'))
      .to eq(['cut has no file plans/moon/cut.md'])
  end

  it 'reads a home plan in the home plans folder' do
    put('home/.claude/plans/cut.md')
    folder('home/mars')
    text = "## Riley\n## Plans\n- cut: ~/.claude/plans/cut.md\n"
    expect(home_hits(text)).to eq([])
  end

  it 'flags a home plan with no file' do
    folder('home/.claude/plans')
    folder('home/mars')
    text = "## Riley\n## Plans\n- cut: ~/.claude/plans/gone.md\n"
    expect(home_hits(text))
      .to eq(['cut has no file ~/.claude/plans/gone.md'])
  end

  it 'flags a plan in another folder of the home' do
    put('home/other/cut.md')
    folder('home/mars')
    text = "## Riley\n## Plans\n- cut: ~/other/cut.md\n"
    expect(home_hits(text)).to eq(['cut is not in plans/moon/'])
  end

  it 'flags a home plan path that climbs out of the home plans folder' do
    folder('home/.claude/plans')
    put('home/x.md')
    folder('home/mars')
    text = "## Riley\n## Plans\n- cut: ~/.claude/plans/../x.md\n"
    expect(home_hits(text)).to eq(['cut is not in plans/moon/'])
  end

  it 'flags a plan that is only in the folder where the person stands' do
    put('plans/moon/cut.md')
    folder('mars')
    text = "## Riley\n## Plans\n- cut: plans/moon/cut.md\n"
    expect(hits(text, 'mars/CLAUDE.local.moon.md'))
      .to eq(['cut has no file plans/moon/cut.md'])
  end

  it 'reads a ~/ plan path from the home' do
    put('home/mars/plans/moon/cut.md')
    text = "## Riley\n## Plans\n- cut: ~/mars/plans/moon/cut.md\n"
    expect(home_hits(text)).to eq([])
  end

  it 'reads a full plan path as it is' do
    put('mars/plans/moon/cut.md')
    text = "## Riley\n## Plans\n- cut: #{dir}/mars/plans/moon/cut.md\n"
    expect(hits(text, "#{dir}/mars/CLAUDE.local.moon.md")).to eq([])
  end

  it 'reads the path after the comma of a plan row' do
    put('plans/moon/cut.md')
    text = "## Riley\n## Plans\n- cut: what it is, plans/moon/cut.md\n"
    expect(hits(text)).to eq([])
  end

  it 'reads the path after the last comma of a plan row' do
    put('plans/moon/cut.md')
    text = "## Riley\n## Plans\n- cut: a, b, plans/moon/cut.md\n"
    expect(hits(text)).to eq([])
  end

  it 'reads a plan row with no comma as before' do
    put('plans/moon/cut.md')
    text = "## Riley\n## Plans\n- cut: plans/moon/cut.md\n"
    expect(hits(text)).to eq([])
  end

  it 'names the path after the comma when that file is missing' do
    folder('plans/moon')
    text = "## Riley\n## Plans\n- cut: what it is, plans/moon/gone.md\n"
    expect(hits(text)).to eq(['cut has no file plans/moon/gone.md'])
  end

  it 'reads a path with a space after the comma' do
    put('plans/moon/my cut.md')
    text = "## Riley\n## Plans\n- cut: what it is, plans/moon/my cut.md\n"
    expect(hits(text)).to eq([])
  end

  let(:todo) { "## Riley\n## Todo\n\nship [cut] now\n" }

  it 'gives a text block under todo in a fork no plan finding' do
    expect(hits(todo)).to eq(['must be "- <key>: <words>"'])
  end
end
