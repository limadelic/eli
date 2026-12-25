require 'stringio'

RSpec.describe Eli::Rulebook do
  let(:out) { StringIO.new }
  let(:err) { StringIO.new }

  def run(*argv)
    described_class.new(argv, out:, err:).code
  end

  it 'prints the core rules and returns 0' do
    expect(run('core')).to eq(0)
    expect(out.string.lines.size).to eq(12)
  end

  it 'prints the fork rules and returns 0' do
    expect(run('fork')).to eq(0)
    expect(out.string.lines.size).to eq(12)
  end

  it 'prints the local rules with the role line' do
    expect(run('local')).to eq(0)
    expect(out.string).to include('- Only an idol or core local has a role line')
  end

  it 'ignores the words after the list name' do
    expect(run('core', 'mars', 'moon')).to eq(0)
    expect(out.string.lines.size).to eq(12)
  end

  it 'prints nothing with no list name' do
    expect(run).to eq(0)
    expect(out.string).to be_empty
  end

  it 'says an unknown list name and returns 1' do
    expect(run('moon')).to eq(1)
    expect(err.string).to eq("unknown rules list moon, use core, fork or local\n")
    expect(out.string).to be_empty
  end
end
