require 'fileutils'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Claude::Files do
  around do |example|
    Dir.mktmpdir do |root|
      Dir.chdir(File.realpath(root)) { example.run }
    end
  end

  def dir = Dir.pwd

  def at(name) = File.join(dir, name)

  def put(name, text)
    FileUtils.mkdir_p(File.dirname(name))
    File.write(name, text)
  end

  def list(args) = described_class.new(args).list

  def unlocked(path, mode)
    File.chmod(mode, path)
    yield
  ensure
    File.chmod(0o755, path)
  end

  it 'takes a CLAUDE.md file' do
    put('CLAUDE.md', "x\n")
    expect(list(['CLAUDE.md'])).to eq(['CLAUDE.md'])
  end

  it 'takes a folder that holds only CLAUDE.md files' do
    put('moon/CLAUDE.md', "x\n")
    expect(list(['moon'])).to eq(['moon/CLAUDE.md'])
  end

  it 'takes a CLAUDE.md that is a link to a file' do
    put('mars/CLAUDE.md', "x\n")
    File.symlink(at('mars/CLAUDE.md'), 'CLAUDE.md')
    expect(list(['CLAUDE.md'])).to eq(['CLAUDE.md'])
  end

  it 'takes a dangling CLAUDE.md link so it is named missing' do
    File.symlink(at('sol'), 'CLAUDE.md')
    expect(list(['CLAUDE.md'])).to eq(['CLAUDE.md'])
  end

  it 'takes a folder with a link to a folder of CLAUDE.md files' do
    put('moon/CLAUDE.md', "x\n")
    put('mars/CLAUDE.md', "x\n")
    File.symlink(at('mars'), 'moon/sol')
    expect(list(['moon'])).to eq(['moon/CLAUDE.md', 'moon/sol/CLAUDE.md'])
  end

  it 'keeps the path of a linked folder as given' do
    put('moon/SKILL.md', "x\n")
    File.symlink(at('moon'), 'sol')
    expect(list(['sol'])).to eq(['sol/SKILL.md'])
  end

  it 'takes a folder with a loop back to itself' do
    put('moon/CLAUDE.md', "x\n")
    File.symlink(at('moon'), 'moon/moon')
    expect(list(['moon'])).to eq(['moon/CLAUDE.md'])
  end

  it 'takes a skill and a CLAUDE.md as two words' do
    put('SKILL.md', "x\n")
    put('CLAUDE.md', "x\n")
    expect(list(['SKILL.md', 'CLAUDE.md'])).to eq(['SKILL.md', 'CLAUDE.md'])
  end

  it 'takes the skill in a folder' do
    put('SKILL.md', "x\n")
    expect(list([dir])).to eq([at('SKILL.md')])
  end

  it 'takes an unreadable folder of a folder so it is reported' do
    Dir.mkdir('locked')
    got = unlocked(at('locked'), 0o000) { list([dir]) }
    expect(got).to eq([at('locked')])
  end

  it 'takes a CLAUDE.md with patterns in a config' do
    put('.eli.yml', "patterns: {}\n")
    put('CLAUDE.md', "x\n")
    expect(list(['CLAUDE.md'])).to eq(['CLAUDE.md'])
  end

  it 'takes an agent file given by its path' do
    put('agents/mars.md', "x\n")
    expect(list(['agents/mars.md'])).to eq(['agents/mars.md'])
  end

  it 'takes the agent files of an agents folder and skips other md files' do
    put('agents/mars.md', "x\n")
    put('notes/x.md', "x\n")
    expect(list(['.'])).to eq(['agents/mars.md'])
  end

  it 'skips a folder in an agents folder that is named like an md file' do
    put('agents/pluto.md/notes.txt', "x\n")
    expect(list(['agents'])).to eq([])
  end

  context 'with a folder named CLAUDE.md' do
    let(:folder) { at('CLAUDE.md') }
    let(:inside) { [] }

    before do
      stub(File).directory?(folder) { true }
      stub(Eli::Local::Walk).new { stub!.targets([folder]) { inside } }
    end

    it 'takes nothing from an empty one' do
      expect(list([folder])).to eq([])
    end

    context 'with a CLAUDE.md inside it' do
      let(:inside) { [File.join(folder, 'CLAUDE.md')] }

      it 'takes the CLAUDE.md inside it' do
        expect(list([folder])).to eq(inside)
      end
    end
  end

  context 'with a CLAUDE.md that is not readable' do
    before { stub(File).readable?('CLAUDE.md') { false } }

    it 'takes the CLAUDE.md' do
      put('CLAUDE.md', "x\n")
      expect(list(['CLAUDE.md'])).to eq(['CLAUDE.md'])
    end
  end
end
