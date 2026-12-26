RSpec.describe Eli::Fork::Orphans do
  def orphans(rel = 'CLAUDE.local.{name}.md', skip: [])
    described_class.new('moon', rel, skip)
  end

  def folder(*names, dirs: [], readable: true, directory: true)
    stub(File).directory? { directory }
    stub(File).readable? { readable }
    stub(Dir).children { names }
    stub(File).file? { |path| !dirs.include?(File.basename(path)) }
  end

  it 'a file with no row is an orphan' do
    folder('CLAUDE.local.sol.md')
    expect(orphans.lines(['nova']))
      .to eq(['moon fork/local CLAUDE.local.sol.md has no row'])
  end

  it 'a file with a row is not an orphan' do
    folder('CLAUDE.local.nova.md')
    expect(orphans.lines(['nova'])).to eq([])
  end

  it 'a file that is not a local is not an orphan' do
    folder('CLAUDE.md')
    expect(orphans.lines(['nova'])).to eq([])
  end

  it 'the index is not an orphan' do
    folder(Eli::Fork::Index::FILE)
    expect(orphans.lines(['nova'])).to eq([])
  end

  it 'a directory named like a local is not an orphan' do
    folder('CLAUDE.local.sol.md', dirs: ['CLAUDE.local.sol.md'])
    expect(orphans.lines(['nova'])).to eq([])
  end

  it 'a skipped file is not an orphan' do
    folder('CLAUDE.local.sol.md')
    expect(orphans(skip: [/sol/]).lines(['nova'])).to eq([])
  end

  it 'a skip row with a null byte skips nothing else' do
    folder('CLAUDE.local.sol.md')
    expect(orphans(skip: [/CLAUDE\0\.md/]).lines(['nova']))
      .to eq(['moon fork/local CLAUDE.local.sol.md has no row'])
  end

  it 'the template of the config decides the wanted names' do
    folder('L-sol.md', 'CLAUDE.local.sol.md')
    expect(orphans('L-{name}.md').lines(['nova']))
      .to eq(['moon fork/local L-sol.md has no row'])
  end

  it 'the scope is the folder of the row' do
    folder('sol.md')
    expect(orphans('locals/{name}.md').lines(['nova']))
      .to eq(['moon fork/local sol.md has no row'])
  end

  it 'a home row gives no line and no lock' do
    folder('L-sol.md')
    expect(orphans('~/L-{name}.md').lines(['nova'])).to eq([])
    expect(orphans('~/L-{name}.md').locked).to eq([])
  end

  it 'a folder that cannot be listed is locked' do
    folder(readable: false)
    expect(orphans.locked).to eq(['moon'])
  end

  it 'a folder that cannot be listed has no lines' do
    folder('CLAUDE.local.sol.md', readable: false)
    expect(orphans.lines(['nova'])).to eq([])
  end

  it 'a folder that is not there is not locked' do
    folder(directory: false)
    expect(orphans.locked).to eq([])
  end

  it 'a listed folder is not locked' do
    folder
    expect(orphans.locked).to eq([])
  end

  it 'gives no line for a row whose folder has a null byte' do
    folder('CLAUDE.local.nova.md')
    expect(orphans("sub\0/CLAUDE.local.{name}.md").lines(['nova']))
      .to eq([])
  end

  it 'gives no line for a template with a null byte' do
    folder('CLAUDE.local.nova.md')
    expect(orphans("CLAUDE.local.{name}\0.md").lines(['sol']))
      .to eq([])
  end

  it 'gives no lock for a row whose folder has a null byte' do
    folder
    expect(orphans("sub\0/CLAUDE.local.{name}.md").locked).to eq([])
  end
end
