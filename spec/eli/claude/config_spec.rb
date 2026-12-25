require 'stringio'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe 'a CLAUDE.md with a config' do
  def run_in(dir, args)
    out = StringIO.new
    err = StringIO.new
    code = Dir.chdir(dir) do
      original = [$stdout, $stderr]
      $stdout, $stderr = out, err
      begin
        Eli::CLI.new(args).run
      ensure
        $stdout, $stderr = original
      end
    end
    [code, out.string, err.string]
  end

  it 'names an unknown key and still lints' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "foo: 1\n")
      File.write(File.join(dir, 'CLAUDE.md'), "* one\n")
      expect(run_in(dir, ['CLAUDE.md'])).to eq([2, "CLAUDE.md:1 bullet * > -\n", ".eli.yml unknown rule foo\n"])
    end
  end

  it 'halts on an invalid value and does not lint' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "bullet: x\n")
      File.write(File.join(dir, 'CLAUDE.md'), "* one\n")
      expect(run_in(dir, ['CLAUDE.md'])).to eq([2, '', ".eli.yml bullet: invalid value \"x\"\n"])
    end
  end

  it 'accepts patterns in a config and still lints' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "patterns: {}\n")
      File.write(File.join(dir, 'CLAUDE.md'), "- one\n")
      expect(run_in(dir, ['CLAUDE.md'])).to eq([0, '', ''])
    end
  end
end
