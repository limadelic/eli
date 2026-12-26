require 'fileutils'
require 'tmpdir'

RSpec.describe Eli::Local::Walk do
  around do |example|
    Dir.mktmpdir do |root|
      Dir.chdir(File.realpath(root)) do
        FileUtils.mkdir_p('work')
        Dir.chdir('work') { example.run }
      end
    end
  end

  def dir = Dir.pwd

  def at(name) = File.join(dir, name)

  def put(name, text)
    FileUtils.mkdir_p(File.dirname(name))
    File.write(name, text)
  end

  def walk(*args) = described_class.new.targets(args)

  it 'keeps only the lintable files of a folder' do
    put('CLAUDE.local.md', '')
    put('notes.md', '')
    expect(walk(dir)).to eq([at('CLAUDE.local.md')])
  end

  it 'stops at a folder that links back to its parent' do
    File.symlink(dir, 'loop')
    expect(walk(dir)).to eq([])
  end

  it 'keeps the files beside a folder that links back to its parent' do
    put('CLAUDE.local.md', '')
    File.symlink(dir, 'loop')
    expect(walk(dir)).to eq([at('CLAUDE.local.md')])
  end

  it 'gives a file that is named as an argument' do
    expect(walk('notes.md')).to eq(['notes.md'])
  end

  it 'gives a path with no ./ at the start for the current folder' do
    put('CLAUDE.local.md', '')
    expect(walk('.')).to eq(['CLAUDE.local.md'])
  end

  it 'keeps an absolute folder absolute' do
    put('CLAUDE.local.md', '')
    expect(walk(dir)).to eq([at('CLAUDE.local.md')])
  end

  it 'walks a node_modules folder named as an argument' do
    put('node_modules/CLAUDE.md', '')
    expect(walk(at('node_modules'))).to eq([at('node_modules/CLAUDE.md')])
  end

  it 'walks a folder under node_modules named as an argument' do
    put('node_modules/x/CLAUDE.md', '')
    expect(walk(at('node_modules/x'))).to eq([at('node_modules/x/CLAUDE.md')])
  end

  it 'skips a nested node_modules folder in a walk' do
    put('a/node_modules/CLAUDE.md', '')
    put('CLAUDE.local.md', '')
    expect(walk(dir)).to eq([at('CLAUDE.local.md')])
  end

  it 'skips a nested .trash folder in a walk' do
    put('.trash/CLAUDE.md', '')
    put('CLAUDE.md', '')
    expect(walk(dir)).to eq([at('CLAUDE.md')])
  end

  it 'skips a folder with only a backup local in a walk' do
    put('CLAUDE.local.mars.md.bak', '')
    expect(walk(dir)).to eq([])
  end

  it 'walks a .claude folder in a walk' do
    put('.claude/CLAUDE.md', '')
    expect(walk(dir)).to eq([at('.claude/CLAUDE.md')])
  end

  it 'skips a symlink named node_modules in a walk' do
    put('../other/CLAUDE.md', '')
    File.symlink('../other', 'node_modules')
    expect(walk(dir)).to eq([])
  end

  it 'gives a SKILL.md link to a missing file' do
    File.symlink(at('nowhere.md'), 'SKILL.md')
    expect(walk(dir)).to eq([at('SKILL.md')])
  end

  it 'gives a SKILL.md link to itself' do
    link = at('SKILL.md')
    File.symlink(link, link)
    expect(walk(dir)).to eq([link])
  end

  describe '.open?' do
    def opens(path, directory:, readable: true, executable: true)
      stub(File).directory?(path) { directory }
      stub(File).readable?(path) { readable }
      stub(File).executable?(path) { executable }
      described_class.open?(path)
    end

    it 'opens a readable file' do
      expect(opens('f', directory: false, readable: true)).to be true
    end

    it 'does not open a file that is not readable' do
      expect(opens('f', directory: false, readable: false)).to be false
    end

    it 'opens a readable and executable folder' do
      expect(opens('d', directory: true, readable: true)).to be true
    end

    it 'does not open a folder that is not executable' do
      expect(opens('d', directory: true, executable: false)).to be false
    end
  end
end
