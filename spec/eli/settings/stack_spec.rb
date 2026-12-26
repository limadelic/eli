require 'fileutils'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Settings::Stack do
  def with_tree
    Dir.mktmpdir do |root|
      home, cwd = %w[home cwd/sub].map { |name| File.join(root, name) }
      FileUtils.mkdir_p([cwd, File.join(home, '.claude', 'skills')])
      yield root, home, cwd
    end
  end

  it 'has no notes without a config' do
    with_tree do |_root, home, cwd|
      stack = described_class.new(cwd, home)
      expect([stack.notes, stack.halted?, stack.unknown?])
        .to eq([[], false, false])
    end
  end

  it 'names an unknown key in the parent layer' do
    with_tree do |root, home, cwd|
      File.write(File.join(root, 'cwd', '.eli.yml'), "foo: 1\n")
      expect(described_class.new(cwd, home).notes)
        .to eq(['../.eli.yml unknown rule foo'])
    end
  end

  it 'names a constructor key as an unknown rule' do
    with_tree do |_root, home, cwd|
      File.write(File.join(cwd, '.eli.yml'), "constructor: 1\n")
      expect(described_class.new(cwd, home).notes)
        .to eq(['.eli.yml unknown rule constructor'])
    end
  end

  it 'halts on an invalid value and gives its json' do
    with_tree do |_root, home, cwd|
      File.write(File.join(cwd, '.eli.yml'), "bullet: x\n")
      stack = described_class.new(cwd, home)
      expect([stack.halted?, stack.notes])
        .to eq([true, ['.eli.yml bullet: invalid value "x"']])
    end
  end

  it 'reads the home skills layer last' do
    with_tree do |_root, home, cwd|
      File.write(File.join(home, '.claude', 'skills', '.eli.yml'), "steps: x\n")
      expect(described_class.new(cwd, home).halted?).to be true
    end
  end

  it 'merges the layers with the nearest value winning' do
    with_tree do |root, home, cwd|
      File.write(File.join(root, '.eli.yml'), "steps: 5\nsections: 3\n")
      File.write(File.join(root, 'cwd', '.eli.yml'), "steps: 1\n")
      expect(described_class.new(cwd, home).merged)
        .to eq('steps' => 1, 'sections' => 3)
    end
  end

  it 'leaves out a layer that does not parse when it merges' do
    with_tree do |root, home, cwd|
      File.write(File.join(root, '.eli.yml'), "steps: 5\n")
      File.write(File.join(root, 'cwd', '.eli.yml'), "a: [unclosed\n")
      expect(described_class.new(cwd, home).merged).to eq('steps' => 5)
    end
  end

  it 'skips a folder named .eli.yml' do
    with_tree do |_root, home, cwd|
      FileUtils.mkdir_p(File.join(cwd, '.eli.yml'))
      expect(described_class.new(cwd, home).notes).to eq([])
    end
  end
end
