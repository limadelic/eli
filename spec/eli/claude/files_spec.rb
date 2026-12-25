require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Claude::Files do
  def list(args, dir)
    described_class.new(args, dir).list
  end

  it 'takes a CLAUDE.md file' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.md'), "x\n")
      expect(list(['CLAUDE.md'], dir)).to eq(['CLAUDE.md'])
    end
  end

  it 'takes a folder that holds only CLAUDE.md files' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      File.write(File.join(dir, 'moon', 'CLAUDE.md'), "x\n")
      Dir.chdir(dir) { expect(list(['moon'], dir)).to eq(['moon/CLAUDE.md']) }
    end
  end

  it 'takes a CLAUDE.md that is a link to a file' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'mars'))
      File.write(File.join(dir, 'mars', 'CLAUDE.md'), "x\n")
      File.symlink(File.join(dir, 'mars', 'CLAUDE.md'), File.join(dir, 'CLAUDE.md'))
      Dir.chdir(dir) { expect(list(['CLAUDE.md'], dir)).to eq(['CLAUDE.md']) }
    end
  end

  it 'takes a dangling CLAUDE.md link so it is named missing' do
    Dir.mktmpdir do |dir|
      File.symlink(File.join(dir, 'sol'), File.join(dir, 'CLAUDE.md'))
      Dir.chdir(dir) { expect(list(['CLAUDE.md'], dir)).to eq(['CLAUDE.md']) }
    end
  end

  it 'takes a folder with a link to a folder of CLAUDE.md files' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      Dir.mkdir(File.join(dir, 'mars'))
      File.write(File.join(dir, 'moon', 'CLAUDE.md'), "x\n")
      File.write(File.join(dir, 'mars', 'CLAUDE.md'), "x\n")
      File.symlink(File.join(dir, 'mars'), File.join(dir, 'moon', 'sol'))
      Dir.chdir(dir) { expect(list(['moon'], dir)).to eq(['moon/CLAUDE.md', 'moon/sol/CLAUDE.md']) }
    end
  end

  it 'takes a folder with a loop back to itself' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      File.write(File.join(dir, 'moon', 'CLAUDE.md'), "x\n")
      File.symlink(File.join(dir, 'moon'), File.join(dir, 'moon', 'moon'))
      Dir.chdir(dir) { expect(list(['moon'], dir)).to eq(['moon/CLAUDE.md']) }
    end
  end

  it 'leaves a skill to npm' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'SKILL.md'), "x\n")
      File.write(File.join(dir, 'CLAUDE.md'), "x\n")
      expect(list(['SKILL.md', 'CLAUDE.md'], dir)).to be_nil
    end
  end

  it 'leaves a folder with a skill to npm' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'SKILL.md'), "x\n")
      expect(list([dir], dir)).to be_nil
    end
  end

  it 'leaves a folder with an unreadable part to npm' do
    Dir.mktmpdir do |dir|
      locked = File.join(dir, 'locked')
      Dir.mkdir(locked)
      File.chmod(0o000, locked)
      expect(list([dir], dir)).to be_nil
    ensure
      File.chmod(0o755, locked)
    end
  end

  it 'leaves a run with patterns in a config to npm' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "patterns: {}\n")
      File.write(File.join(dir, 'CLAUDE.md'), "x\n")
      expect(list(['CLAUDE.md'], dir)).to be_nil
    end
  end
end
