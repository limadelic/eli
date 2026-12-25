require 'stringio'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::CLI do
  def run_in(dir, args)
    out = StringIO.new
    err = StringIO.new
    code = Dir.chdir(dir) do
      original = [$stdout, $stderr]
      $stdout, $stderr = out, err
      begin
        described_class.new(args).run
      ensure
        $stdout, $stderr = original
      end
    end
    [code, out.string, err.string]
  end

  it 'runs a CLAUDE.md in ruby without the npm eli' do
    expect(Eli::Npm).not_to receive(:new)
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.md'), "* one\n")
      expect(run_in(dir, ['CLAUDE.md'])).to eq([1, "CLAUDE.md:1 bullet * > -\n", ''])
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

  it 'reads the files in node path order' do
    Dir.mktmpdir do |dir|
      %w[Moon mars].each do |name|
        Dir.mkdir(File.join(dir, name))
        File.write(File.join(dir, name, 'CLAUDE.md'), "* one\n")
      end
      expect(run_in(dir, ['Moon/CLAUDE.md', 'mars/CLAUDE.md'])).to eq([1, "mars/CLAUDE.md:1 bullet * > -\nMoon/CLAUDE.md:1 bullet * > -\n", ''])
    end
  end

  it 'reads a file given twice with its hits sorted by line and rule' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.md'), "* a [x](mars.md)\n")
      expect(run_in(dir, ['CLAUDE.md', 'CLAUDE.md'])).to eq([1, "CLAUDE.md:1 bullet * > -\nCLAUDE.md:1 bullet * > -\nCLAUDE.md:1 link mars.md does not exist\nCLAUDE.md:1 link mars.md does not exist\n", ''])
    end
  end
end
