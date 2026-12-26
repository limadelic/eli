require 'fileutils'
require 'pathname'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Settings::Layer do
  around do |example|
    Dir.mktmpdir do |tmp|
      Dir.chdir(File.realpath(tmp)) do
        FileUtils.mkdir_p(%w[home/.claude home/proj/sub outside/sub dots proj])
        example.run
      end
    end
  end

  def dir = Dir.pwd

  def at(name) = "#{dir}/#{name}"

  def put(name, text)
    FileUtils.mkdir_p(File.dirname(at(name)))
    File.write(at(name), text)
  end

  def layer_at(name)
    described_class.new(Pathname.new(at(name)), Pathname.new(dir))
  end

  def layer_of(text)
    put('.eli.yml', text)
    layer_at('.eli.yml')
  end

  def note_at(path, cwd, home)
    described_class.new(Pathname.new(path), cwd, home).note
  end

  def tag(name) = ".eli.yml has a tag #{name}, eli takes no tags"

  it 'names a file above the cwd under the home with ~' do
    put('home/proj/.eli.yml', "a: [\n")
    expect(note_at(at('home/proj/.eli.yml'), at('home/proj/sub'), at('home')))
      .to eq('~/proj/.eli.yml does not parse')
  end

  it 'names a file under a home that is a symlink with ~' do
    put('home/proj/.eli.yml', "a: [\n")
    File.symlink(at('home'), at('link'))
    path = at('home/proj/.eli.yml')
    expect(note_at(path, at('link/proj/sub'), at('link')))
      .to eq('~/proj/.eli.yml does not parse')
  end

  it 'names a file outside the home by its full path' do
    put('outside/.eli.yml', "a: [\n")
    path = at('outside/.eli.yml')
    expect(note_at(path, at('outside/sub'), at('home')))
      .to eq("#{path} does not parse")
  end

  it 'names a linked file in the cwd by its link' do
    put('dots/eli.yml', "a: [\n")
    File.symlink(at('dots/eli.yml'), at('proj/.eli.yml'))
    expect(note_at(at('proj/.eli.yml'), at('proj'), at('home')))
      .to eq('.eli.yml does not parse')
  end

  it 'names a linked file under the home by its link with ~' do
    put('dots/eli.yml', "a: [\n")
    File.symlink(at('dots/eli.yml'), at('home/.claude/.eli.yml'))
    expect(note_at(at('home/.claude/.eli.yml'), dir, at('home')))
      .to eq('~/.claude/.eli.yml does not parse')
  end

  it 'reads a map' do
    layer = layer_of("bullet: '*'\n")
    expect([layer.ok?, layer.map]).to eq([true, { 'bullet' => '*' }])
  end

  it 'reads an empty file as an empty map' do
    expect(layer_of('').map).to eq({})
  end

  it 'says a list is not a map' do
    expect(layer_of("- one\n").note).to eq('.eli.yml is not a map')
  end

  it 'says a config that does not parse does not parse' do
    expect(layer_of("a: [\n").note).to eq('.eli.yml does not parse')
  end

  it 'says a key written two times does not parse' do
    expect(layer_of("sections: 2\nsections: 3\n").note)
      .to eq('.eli.yml does not parse')
  end

  it 'reads a yaml date as its text' do
    layer = layer_of("step: 2024-01-01\n")
    expect([layer.ok?, layer.map]).to eq([true, { 'step' => '2024-01-01' }])
  end

  it 'says a file that is UTF-16' do
    File.binwrite(at('.eli.yml'), "\uFEFFa: 1\n".encode('UTF-16LE'))
    expect(layer_at('.eli.yml').note).to eq('.eli.yml is not UTF-8')
  end

  it 'says a file that cannot be read' do
    put('.eli.yml', "a: 1\n")
    File.chmod(0, at('.eli.yml'))
    expect(layer_at('.eli.yml').note).to eq('.eli.yml cannot be read')
    File.chmod(0o644, at('.eli.yml'))
  end

  it 'names a yaml tag as written, with no ruby object made' do
    expect(layer_of("sections: !!binary /w==\n").notes)
      .to eq([tag('!!binary')])
  end

  it 'names each tag in the order of the file' do
    expect(layer_of("x: !foo 1\ny: !ruby/object:Object {}\n").notes)
      .to eq([tag('!foo'), tag('!ruby/object:Object')])
  end

  it 'names a tag on a top map' do
    expect(layer_of("!!map\na: 1\n").note).to eq(tag('!!map'))
  end

  it 'names a tag on a key' do
    expect(layer_of("!foo a: 1\n").note).to eq(tag('!foo'))
  end

  it 'names a tag on a value' do
    expect(layer_of("b: !!seq [c]\n").note).to eq(tag('!!seq'))
  end

  it 'names a tag on a list item' do
    expect(layer_of("- !!str c\n").note).to eq(tag('!!str'))
  end

  it 'names only the tags of a file with a tag and a key written two times' do
    expect(layer_of("sections: !!binary /w==\nsections: 3\n").notes)
      .to eq([tag('!!binary')])
  end

  it 'says a file that does not parse does not parse, tag or not' do
    expect(layer_of("x: !foo [\n").note).to eq('.eli.yml does not parse')
  end

  it 'reads a bang in quotes or inside a word as text' do
    layer = layer_of("a: '!foo'\nb: x!y\nc: \"!bar\"\n")
    expect([layer.ok?, layer.map])
      .to eq([true, { 'a' => '!foo', 'b' => 'x!y', 'c' => '!bar' }])
  end

  context 'when the global config cannot be read' do
    let(:path) { Object.new }
    let(:layer) { described_class.new(path, '/nowhere/proj', '/nowhere/home') }

    before do
      stub(path).to_path { '/nowhere/home/.claude/.eli.yml' }
      stub(path).readable? { false }
    end

    it 'names it by its home path' do
      expect(layer.note).to eq('~/.claude/.eli.yml cannot be read')
    end
  end
end
