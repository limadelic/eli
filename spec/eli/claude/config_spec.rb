require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe 'a CLAUDE.md with a config' do
  include Capture

  around do |example|
    Dir.mktmpdir do |root|
      Dir.chdir(File.realpath(root)) { example.run }
    end
  end

  def dir = Dir.pwd

  def put(name, text) = File.write(name, text)

  def lint = run_in(dir, ['CLAUDE.md'])

  def row(text) = "#{text}\n"

  it 'exits 2 and shows the bullet of a CLAUDE.md' do
    put('.eli.yml', "foo: 1\n")
    put('CLAUDE.md', "* one\n")
    expect(lint.first(2)).to eq([2, row('CLAUDE.md:1 bullet * must be -')])
  end

  it 'names an unknown key and still lints' do
    put('.eli.yml', "foo: 1\n")
    put('CLAUDE.md', "* one\n")
    expect(lint.last).to eq(row('.eli.yml unknown rule foo'))
  end

  it 'halts on an invalid value and does not lint' do
    put('.eli.yml', "bullet: x\n")
    put('CLAUDE.md', "* one\n")
    expect(lint).to eq([2, '', row('.eli.yml bullet: invalid value "x"')])
  end

  it 'does not apply a config to a CLAUDE.md' do
    put('.eli.yml', "sections: 1\nsteps: 1\nbullet: \"*\"\n")
    put('CLAUDE.md', "## a\n\n- one\n- two\n\n## b\n")
    expect(lint).to eq([0, '', ''])
  end

  it 'loads the config sample of the README clean' do
    readme = File.expand_path('../../../README.md', __dir__)
    sample = File.read(readme)[/```yaml\n(branches:.*?)```/m, 1]
    put('.eli.yml', sample)
    put('CLAUDE.md', "- one\n")
    expect(lint).to eq([0, '', ''])
  end

  it 'accepts branches in a config and still lints' do
    put('.eli.yml', "branches: [mars]\n")
    put('CLAUDE.md', "- one\n")
    expect(lint).to eq([0, '', ''])
  end

  it 'accepts global in a config and still lints' do
    put('.eli.yml', "global: { bullets: { max: 9 } }\n")
    put('CLAUDE.md', "- one\n")
    expect(lint).to eq([0, '', ''])
  end

  it 'accepts patterns in a config and still lints' do
    put('.eli.yml', "patterns: {}\n")
    put('CLAUDE.md', "- one\n")
    expect(lint).to eq([0, '', ''])
  end
end
