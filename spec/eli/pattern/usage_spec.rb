require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Pattern::Usage do
  def lines(folders)
    Dir.mktmpdir { |dir| Dir.chdir(dir) { check(folders) } }
  end

  def check(folders)
    Dir.mkdir('moon')
    File.write('plain.md', "x\n")
    described_class.new('solo', folders).lines
  end

  it 'names a pattern with no folder' do
    expect(lines([])).to eq(['usage: solo needs a folder'])
  end

  it 'gives no line for a folder that is there' do
    expect(lines(['moon'])).to eq([])
  end

  it 'names a file typed in place of a folder' do
    expect(lines(['plain.md'])).to eq(['usage: plain.md is not a folder'])
  end

  it 'names a folder that does not exist' do
    expect(lines(['nope'])).to eq(['usage: nope is not a folder'])
  end

  it 'names each wrong folder in the order typed and no other' do
    expect(lines(['nope', 'moon', 'plain.md'])).to eq(
      ['usage: nope is not a folder', 'usage: plain.md is not a folder']
    )
  end

  it 'names the root folder as not named' do
    expect(lines(['/'])).to eq(['usage: solo needs a named folder'])
  end
end
