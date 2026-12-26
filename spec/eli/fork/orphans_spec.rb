RSpec.describe Eli::Fork::Orphans do
  def orphans(folder, rel = 'CLAUDE.local.{name}.md', skip: [])
    described_class.new(folder, rel, skip)
  end

  def folder(path, *names, dirs: [], readable: true)
    stub(File).directory?(path) { true }
    stub(File).readable?(path) { readable }
    stub(Dir).children(path) { names }
    names.each { |name| stub_file(File.join(path, name), !dirs.include?(name)) }
  end

  def stub_file(path, file) = stub(File).file?(path) { file }

  def gone(path) = stub(File).directory?(path) { false }

  before do
    folder('moon/sol/.', 'CLAUDE.local.sol.md')
    folder('moon/nova/.', 'CLAUDE.local.nova.md')
    folder('moon/claude/.', 'CLAUDE.md')
    folder('moon/index/.', Eli::Fork::Index::FILE)
    folder('moon/dirs/.', 'CLAUDE.local.sol.md', dirs: ['CLAUDE.local.sol.md'])
    folder('moon/tpl/.', 'L-sol.md', 'CLAUDE.local.sol.md')
    folder('moon/locals', 'sol.md')
    folder('moon/locked/.', 'CLAUDE.local.sol.md', readable: false)
    folder('moon/cell/locked', readable: false)
    folder('moon/listed/.')
    gone('moon/gone/.')
  end

  it 'a file with no row is an orphan' do
    expect(orphans('moon/sol').lines(['nova']))
      .to eq(['moon/sol fork/local CLAUDE.local.sol.md has no row'])
  end

  it 'a file with a row is not an orphan' do
    expect(orphans('moon/nova').lines(['nova'])).to eq([])
  end

  it 'a file that is not a local is not an orphan' do
    expect(orphans('moon/claude').lines(['nova'])).to eq([])
  end

  it 'the index is not an orphan of a template that matches it' do
    expect(orphans('moon/index', '{name}.md').lines(['nova'])).to eq([])
  end

  it 'a directory named like a local is not an orphan' do
    expect(orphans('moon/dirs').lines(['nova'])).to eq([])
  end

  it 'a skipped file is not an orphan' do
    expect(orphans('moon/sol', skip: [/sol/]).lines(['nova'])).to eq([])
  end

  it 'a skip row with a null byte skips nothing else' do
    expect(orphans('moon/sol', skip: [/CLAUDE\0\.md/]).lines(['nova']))
      .to eq(['moon/sol fork/local CLAUDE.local.sol.md has no row'])
  end

  it 'the template of the config decides the wanted names' do
    expect(orphans('moon/tpl', 'L-{name}.md').lines(['nova']))
      .to eq(['moon/tpl fork/local L-sol.md has no row'])
  end

  it 'the scope is the folder of the row' do
    expect(orphans('moon', 'locals/{name}.md').lines(['nova']))
      .to eq(['moon fork/local sol.md has no row'])
  end

  context 'a home row' do
    subject(:home) { orphans('moon/sol', '~/L-{name}.md') }

    it 'gives no line' do
      expect(home.lines(['nova'])).to eq([])
    end

    it 'gives no lock' do
      expect(home.locked).to eq([])
    end
  end

  it 'a folder that cannot be listed is locked' do
    expect(orphans('moon/locked').locked).to eq(['moon/locked'])
  end

  it 'a row in a subfolder that cannot be listed is locked by it' do
    expect(orphans('moon', 'cell/locked/{name}.md').locked)
      .to eq(['moon/cell/locked'])
  end

  it 'a folder that cannot be listed has no lines' do
    expect(orphans('moon/locked').lines(['nova'])).to eq([])
  end

  it 'a folder that is not there is not locked' do
    expect(orphans('moon/gone').locked).to eq([])
  end

  it 'a listed folder is not locked' do
    expect(orphans('moon/listed').locked).to eq([])
  end

  it 'gives no line for a row whose folder has a null byte' do
    expect(
      orphans('moon/nova', "sub\0/CLAUDE.local.{name}.md").lines(['nova'])
    ).to eq([])
  end

  it 'gives no line for a template with a null byte' do
    expect(orphans('moon/nova', "CLAUDE.local.{name}\0.md").lines(['sol']))
      .to eq([])
  end

  it 'gives no lock for a row whose folder has a null byte' do
    expect(orphans('moon/nova', "sub\0/CLAUDE.local.{name}.md").locked)
      .to eq([])
  end
end
