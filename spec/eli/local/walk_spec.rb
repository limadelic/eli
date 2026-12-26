require 'fileutils'
require 'tmpdir'

RSpec.describe Eli::Local::Walk do
  it 'keeps only the lintable files of a folder' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.local.md'), '')
      File.write(File.join(dir, 'notes.md'), '')

      expect(described_class.new.targets([dir]))
        .to eq([File.join(dir, 'CLAUDE.local.md')])
    end
  end

  it 'stops at a folder that links back to its parent' do
    Dir.mktmpdir do |dir|
      File.symlink(dir, File.join(dir, 'loop'))

      expect(described_class.new.targets([dir])).to eq([])
    end
  end

  it 'keeps the files beside a folder that links back to its parent' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.local.md'), '')
      File.symlink(dir, File.join(dir, 'loop'))

      expect(described_class.new.targets([dir]))
        .to eq([File.join(dir, 'CLAUDE.local.md')])
    end
  end

  it 'gives a file that is named as an argument' do
    expect(described_class.new.targets(['notes.md'])).to eq(['notes.md'])
  end

  it 'gives a path with no ./ at the start for the current folder' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.local.md'), '')
      Dir.chdir(dir) do
        expect(described_class.new.targets(['.'])).to eq(['CLAUDE.local.md'])
      end
    end
  end

  it 'keeps an absolute folder absolute' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.local.md'), '')

      expect(described_class.new.targets([dir]))
        .to eq([File.join(dir, 'CLAUDE.local.md')])
    end
  end

  it 'walks a node_modules folder named as an argument' do
    Dir.mktmpdir do |dir|
      FileUtils.mkdir_p(File.join(dir, 'node_modules'))
      File.write(File.join(dir, 'node_modules', 'CLAUDE.md'), '')

      expect(described_class.new.targets([File.join(dir, 'node_modules')]))
        .to eq([File.join(dir, 'node_modules', 'CLAUDE.md')])
    end
  end

  it 'walks a folder under node_modules named as an argument' do
    Dir.mktmpdir do |dir|
      FileUtils.mkdir_p(File.join(dir, 'node_modules', 'x'))
      File.write(File.join(dir, 'node_modules', 'x', 'CLAUDE.md'), '')

      expect(described_class.new.targets([File.join(dir, 'node_modules', 'x')]))
        .to eq([File.join(dir, 'node_modules', 'x', 'CLAUDE.md')])
    end
  end

  it 'skips a nested node_modules folder in a walk' do
    Dir.mktmpdir do |dir|
      FileUtils.mkdir_p(File.join(dir, 'a', 'node_modules'))
      File.write(File.join(dir, 'a', 'node_modules', 'CLAUDE.md'), '')
      File.write(File.join(dir, 'CLAUDE.local.md'), '')

      expect(described_class.new.targets([dir]))
        .to eq([File.join(dir, 'CLAUDE.local.md')])
    end
  end

  it 'skips a nested .trash folder in a walk' do
    Dir.mktmpdir do |dir|
      FileUtils.mkdir_p(File.join(dir, '.trash'))
      File.write(File.join(dir, '.trash', 'CLAUDE.md'), '')
      File.write(File.join(dir, 'CLAUDE.md'), '')

      expect(described_class.new.targets([dir]))
        .to eq([File.join(dir, 'CLAUDE.md')])
    end
  end

  it 'walks a .claude folder in a walk' do
    Dir.mktmpdir do |dir|
      FileUtils.mkdir_p(File.join(dir, '.claude'))
      File.write(File.join(dir, '.claude', 'CLAUDE.md'), '')

      expect(described_class.new.targets([dir]))
        .to eq([File.join(dir, '.claude', 'CLAUDE.md')])
    end
  end

  it 'skips a symlink named node_modules in a walk' do
    Dir.mktmpdir do |dir|
      Dir.mktmpdir do |other|
        File.write(File.join(other, 'CLAUDE.md'), '')
        File.symlink(other, File.join(dir, 'node_modules'))

        expect(described_class.new.targets([dir])).to eq([])
      end
    end
  end

  it 'gives a SKILL.md link to a missing file' do
    Dir.mktmpdir do |dir|
      File.symlink(File.join(dir, 'nowhere.md'), File.join(dir, 'SKILL.md'))

      expect(described_class.new.targets([dir]))
        .to eq([File.join(dir, 'SKILL.md')])
    end
  end

  it 'gives a SKILL.md link to itself' do
    Dir.mktmpdir do |dir|
      link = File.join(dir, 'SKILL.md')
      File.symlink(link, link)

      expect(described_class.new.targets([dir])).to eq([link])
    end
  end
end
