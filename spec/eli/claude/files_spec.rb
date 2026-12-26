require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Claude::Files do
  def list(args)
    described_class.new(args).list
  end

  it 'takes a CLAUDE.md file' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.md'), "x\n")
      expect(list(['CLAUDE.md'])).to eq(['CLAUDE.md'])
    end
  end

  it 'takes a folder that holds only CLAUDE.md files' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      File.write(File.join(dir, 'moon', 'CLAUDE.md'), "x\n")
      Dir.chdir(dir) { expect(list(['moon'])).to eq(['moon/CLAUDE.md']) }
    end
  end

  it 'takes a CLAUDE.md that is a link to a file' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'mars'))
      File.write(File.join(dir, 'mars', 'CLAUDE.md'), "x\n")
      File.symlink(
        File.join(dir, 'mars', 'CLAUDE.md'), File.join(dir, 'CLAUDE.md')
      )
      Dir.chdir(dir) { expect(list(['CLAUDE.md'])).to eq(['CLAUDE.md']) }
    end
  end

  it 'takes a dangling CLAUDE.md link so it is named missing' do
    Dir.mktmpdir do |dir|
      File.symlink(File.join(dir, 'sol'), File.join(dir, 'CLAUDE.md'))
      Dir.chdir(dir) { expect(list(['CLAUDE.md'])).to eq(['CLAUDE.md']) }
    end
  end

  it 'takes a folder with a link to a folder of CLAUDE.md files' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      Dir.mkdir(File.join(dir, 'mars'))
      File.write(File.join(dir, 'moon', 'CLAUDE.md'), "x\n")
      File.write(File.join(dir, 'mars', 'CLAUDE.md'), "x\n")
      File.symlink(File.join(dir, 'mars'), File.join(dir, 'moon', 'sol'))
      Dir.chdir(dir) do
        expect(list(['moon'])).to eq(['moon/CLAUDE.md', 'moon/sol/CLAUDE.md'])
      end
    end
  end

  it 'takes a folder with a loop back to itself' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      File.write(File.join(dir, 'moon', 'CLAUDE.md'), "x\n")
      File.symlink(File.join(dir, 'moon'), File.join(dir, 'moon', 'moon'))
      Dir.chdir(dir) { expect(list(['moon'])).to eq(['moon/CLAUDE.md']) }
    end
  end

  it 'takes a skill and a CLAUDE.md as two words' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'SKILL.md'), "x\n")
      File.write(File.join(dir, 'CLAUDE.md'), "x\n")
      expect(list(['SKILL.md', 'CLAUDE.md'])).to eq(['SKILL.md', 'CLAUDE.md'])
    end
  end

  it 'takes the skill in a folder' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'SKILL.md'), "x\n")
      expect(list([dir])).to eq(["#{dir}/SKILL.md"])
    end
  end

  it 'takes the readable files of a folder with an unreadable part' do
    Dir.mktmpdir do |dir|
      locked = File.join(dir, 'locked')
      Dir.mkdir(locked)
      File.chmod(0o000, locked)
      expect(list([dir])).to eq([])
    ensure
      File.chmod(0o755, locked)
    end
  end

  it 'takes a CLAUDE.md with patterns in a config' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "patterns: {}\n")
      File.write(File.join(dir, 'CLAUDE.md'), "x\n")
      expect(list(['CLAUDE.md'])).to eq(['CLAUDE.md'])
    end
  end
end
