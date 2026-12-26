require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::CLI do
  include Capture

  it 'runs a CLAUDE.md in ruby' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.md'), "* one\n")
      expect(run_in(dir, ['CLAUDE.md']))
        .to eq([1, "CLAUDE.md:1 bullet * > -\n", ''])
    end
  end

  it 'reads a CLAUDE.md from its own folder' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      File.write(File.join(dir, 'moon', 'CLAUDE.md'), "* one\n")
      expect(run_in(File.join(dir, 'moon'), ['CLAUDE.md']))
        .to eq([1, "CLAUDE.md:1 bullet * > -\n", ''])
    end
  end

  it 'returns 0 for a clean CLAUDE.md' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.md'), "- one\n")
      expect(run_in(dir, ['CLAUDE.md'])).to eq([0, '', ''])
    end
  end

  it 'returns 2 and names a missing CLAUDE.md' do
    Dir.mktmpdir do |dir|
      expect(run_in(dir, ['CLAUDE.md'])).to eq([2, '', "no file CLAUDE.md\n"])
    end
  end

  it 'reads the files in path order, ignoring case' do
    Dir.mktmpdir do |dir|
      %w[Moon mars].each do |name|
        Dir.mkdir(File.join(dir, name))
        File.write(File.join(dir, name, 'CLAUDE.md'), "* one\n")
      end
      expect(run_in(dir, ['Moon/CLAUDE.md', 'mars/CLAUDE.md']))
        .to eq(
          [
            1,
            "mars/CLAUDE.md:1 bullet * > -\n" \
            "Moon/CLAUDE.md:1 bullet * > -\n",
            ''
          ]
        )
    end
  end

  it 'reads a file given twice with its hits sorted by line and rule' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.md'), "* a [x](mars.md)\n")
      expect(run_in(dir, ['CLAUDE.md', 'CLAUDE.md']))
        .to eq(
          [
            1,
            "CLAUDE.md:1 bullet * > -\nCLAUDE.md:1 bullet * > -\n" \
            "CLAUDE.md:1 link mars.md does not exist\n" \
            "CLAUDE.md:1 link mars.md does not exist\n",
            ''
          ]
        )
    end
  end
end
