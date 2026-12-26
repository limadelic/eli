require 'fileutils'
require 'pathname'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Settings::Layer do
  def layer_of(text)
    Dir.mktmpdir do |dir|
      path = Pathname.new(dir) + '.eli.yml'
      File.write(path, text)
      described_class.new(path, Pathname.new(dir))
    end
  end

  def note_at(path, cwd, home)
    described_class.new(Pathname.new(path), cwd, home).note
  end

  it 'names a file above the cwd under the home with ~' do
    Dir.mktmpdir do |home|
      FileUtils.mkdir_p(File.join(home, 'proj', 'sub'))
      path = File.join(home, 'proj', '.eli.yml')
      File.write(path, "a: [\n")
      expect(note_at(path, File.join(home, 'proj', 'sub'), home))
        .to eq('~/proj/.eli.yml does not parse')
    end
  end

  it 'names a file under a home that is a symlink with ~' do
    Dir.mktmpdir do |root|
      home = File.join(root, 'home')
      FileUtils.mkdir_p(File.join(home, 'proj', 'sub'))
      File.symlink(home, File.join(root, 'link'))
      path = File.join(home, 'proj', '.eli.yml')
      File.write(path, "a: [\n")
      cwd = File.join(root, 'link', 'proj', 'sub')
      expect(note_at(path, cwd, File.join(root, 'link')))
        .to eq('~/proj/.eli.yml does not parse')
    end
  end

  it 'names a file outside the home by its full path' do
    Dir.mktmpdir do |outside|
      Dir.mktmpdir do |home|
        FileUtils.mkdir_p(File.join(outside, 'sub'))
        path = File.join(outside, '.eli.yml')
        File.write(path, "a: [\n")
        expect(note_at(path, File.join(outside, 'sub'), home))
          .to eq("#{path} does not parse")
      end
    end
  end

  it 'names a linked file in the cwd by its link' do
    Dir.mktmpdir do |root|
      FileUtils.mkdir_p(File.join(root, 'dots'))
      File.write(File.join(root, 'dots', 'eli.yml'), "a: [\n")
      cwd = File.join(root, 'proj')
      FileUtils.mkdir_p(cwd)
      path = File.join(cwd, '.eli.yml')
      File.symlink(File.join(root, 'dots', 'eli.yml'), path)
      expect(note_at(path, cwd, File.join(root, 'home')))
        .to eq('.eli.yml does not parse')
    end
  end

  it 'names a linked file under the home by its link with ~' do
    Dir.mktmpdir do |root|
      home = File.join(root, 'home')
      FileUtils.mkdir_p(File.join(home, '.claude'))
      FileUtils.mkdir_p(File.join(root, 'dots'))
      File.write(File.join(root, 'dots', 'eli.yml'), "a: [\n")
      path = File.join(home, '.claude', '.eli.yml')
      File.symlink(File.join(root, 'dots', 'eli.yml'), path)
      expect(note_at(path, root, home))
        .to eq('~/.claude/.eli.yml does not parse')
    end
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
    Dir.mktmpdir do |dir|
      path = Pathname.new(dir) + '.eli.yml'
      File.binwrite(path, "\uFEFFa: 1\n".encode('UTF-16LE'))
      expect(described_class.new(path, Pathname.new(dir)).note)
        .to eq('.eli.yml is not UTF-8')
    end
  end

  it 'says a file that cannot be read' do
    Dir.mktmpdir do |dir|
      path = Pathname.new(dir) + '.eli.yml'
      File.write(path, "a: 1\n")
      File.chmod(0, path)
      expect(described_class.new(path, Pathname.new(dir)).note)
        .to eq('.eli.yml cannot be read')
      File.chmod(0o644, path)
    end
  end

  it 'names a yaml tag as written, with no ruby object made' do
    expect(layer_of("sections: !!binary /w==\n").notes)
      .to eq(['.eli.yml has a tag !!binary, eli takes no tags'])
  end

  it 'names each tag in the order of the file' do
    expect(layer_of("x: !foo 1\ny: !ruby/object:Object {}\n").notes)
      .to eq(
        [
          '.eli.yml has a tag !foo, eli takes no tags',
          '.eli.yml has a tag !ruby/object:Object, eli takes no tags'
        ]
      )
  end

  it 'names a tag on a top map, a key, a list and a value' do
    expect(layer_of("!!map\na: 1\n").note)
      .to eq('.eli.yml has a tag !!map, eli takes no tags')
    expect(layer_of("!foo a: 1\n").note)
      .to eq('.eli.yml has a tag !foo, eli takes no tags')
    expect(layer_of("b: !!seq [c]\n").note)
      .to eq('.eli.yml has a tag !!seq, eli takes no tags')
    expect(layer_of("- !!str c\n").note)
      .to eq('.eli.yml has a tag !!str, eli takes no tags')
  end

  it 'names only the tags of a file with a tag and a key written two times' do
    expect(layer_of("sections: !!binary /w==\nsections: 3\n").notes)
      .to eq(['.eli.yml has a tag !!binary, eli takes no tags'])
  end

  it 'says a file that does not parse does not parse, tag or not' do
    expect(layer_of("x: !foo [\n").note).to eq('.eli.yml does not parse')
  end

  it 'reads a bang in quotes or inside a word as text' do
    layer = layer_of("a: '!foo'\nb: x!y\nc: \"!bar\"\n")
    expect([layer.ok?, layer.map])
      .to eq([true, { 'a' => '!foo', 'b' => 'x!y', 'c' => '!bar' }])
  end
end
