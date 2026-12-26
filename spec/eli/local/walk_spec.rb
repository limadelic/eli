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
end
