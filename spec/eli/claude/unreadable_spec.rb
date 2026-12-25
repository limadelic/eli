require 'stringio'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe 'a CLAUDE.md that cannot be read' do
  def files(args, dir)
    Eli::Claude::Files.new(args, dir).list
  end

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

  it 'takes an unreadable CLAUDE.md in ruby' do
    Dir.mktmpdir do |dir|
      file = File.join(dir, 'CLAUDE.md')
      File.write(file, "* one\n")
      File.chmod(0o000, file)
      expect(files(['CLAUDE.md'], dir)).to eq(['CLAUDE.md'])
    ensure
      File.chmod(0o644, file)
    end
  end

  it 'returns 2 and names an unreadable CLAUDE.md' do
    Dir.mktmpdir do |dir|
      file = File.join(dir, 'CLAUDE.md')
      File.write(file, "- one\n")
      File.chmod(0o000, file)
      expect(run_in(dir, ['CLAUDE.md'])).to eq([2, '', "CLAUDE.md cannot be read\n"])
    ensure
      File.chmod(0o644, file)
    end
  end

  it 'takes a folder named CLAUDE.md that holds no file' do
    Dir.mktmpdir do |dir|
      folder = File.join(dir, 'CLAUDE.md')
      Dir.mkdir(folder)
      expect(files([folder], dir)).to eq([])
    end
  end

  it 'lints a CLAUDE.md file inside a folder named CLAUDE.md' do
    Dir.mktmpdir do |dir|
      folder = File.join(dir, 'CLAUDE.md')
      Dir.mkdir(folder)
      File.write(File.join(folder, 'CLAUDE.md'), "* one\n")
      expect(run_in(dir, [folder])[1]).to eq("#{folder}/CLAUDE.md:1 bullet * > -\n")
    end
  end
end
