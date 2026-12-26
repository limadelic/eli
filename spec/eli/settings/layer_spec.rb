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
end
