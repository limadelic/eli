require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe 'a CLAUDE.md with a config' do
  include Capture

  it 'names an unknown key and still lints' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "foo: 1\n")
      File.write(File.join(dir, 'CLAUDE.md'), "* one\n")
      expect(run_in(dir, ['CLAUDE.md']))
        .to eq(
          [
            2,
            "CLAUDE.md:1 bullet * must be -\n",
            ".eli.yml unknown rule foo\n"
          ]
        )
    end
  end

  it 'halts on an invalid value and does not lint' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "bullet: x\n")
      File.write(File.join(dir, 'CLAUDE.md'), "* one\n")
      expect(run_in(dir, ['CLAUDE.md']))
        .to eq([2, '', ".eli.yml bullet: invalid value \"x\"\n"])
    end
  end

  it 'does not apply a config to a CLAUDE.md' do
    Dir.mktmpdir do |dir|
      config = "sections: 1\nsteps: 1\nbullet: \"*\"\n"
      File.write(File.join(dir, '.eli.yml'), config)
      File.write(File.join(dir, 'CLAUDE.md'), "## a\n\n- one\n- two\n\n## b\n")
      expect(run_in(dir, ['CLAUDE.md'])).to eq([0, '', ''])
    end
  end

  it 'loads the config sample of the README clean' do
    readme = File.expand_path('../../../README.md', __dir__)
    sample = File.read(readme)[/```yaml\n(branches:.*?)```/m, 1]
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), sample)
      File.write(File.join(dir, 'CLAUDE.md'), "- one\n")
      expect(run_in(dir, ['CLAUDE.md'])).to eq([0, '', ''])
    end
  end

  it 'accepts branches in a config and still lints' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "branches: [mars]\n")
      File.write(File.join(dir, 'CLAUDE.md'), "- one\n")
      expect(run_in(dir, ['CLAUDE.md'])).to eq([0, '', ''])
    end
  end

  it 'accepts global in a config and still lints' do
    Dir.mktmpdir do |dir|
      config = "global: { bullets: { max: 9 } }\n"
      File.write(File.join(dir, '.eli.yml'), config)
      File.write(File.join(dir, 'CLAUDE.md'), "- one\n")
      expect(run_in(dir, ['CLAUDE.md'])).to eq([0, '', ''])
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
