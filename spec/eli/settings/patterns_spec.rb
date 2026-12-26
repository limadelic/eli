require_relative '../../spec_helper'

RSpec.describe Eli::Settings::Patterns do
  it 'says a kind that is not known' do
    hint = Eli::Settings::Patterns::HINT
    fault = %(patterns: duo unknown kind "bogus", #{hint})
    expect(described_class.faults('duo' => { 'bogus' => 'x' })).to eq([fault])
  end

  it 'says a path that is not a string' do
    expect(described_class.faults('duo' => { 'claude' => 5 }))
      .to eq(['patterns: duo.claude is not a path'])
  end

  it 'says an empty path' do
    expect(described_class.faults('duo' => { 'claude' => '' }))
      .to eq(['patterns: duo.claude is not a path'])
  end

  it 'says a path of spaces' do
    expect(described_class.faults('duo' => { 'claude' => '   ' }))
      .to eq(['patterns: duo.claude is not a path'])
  end

  it 'says a local path with no {name}' do
    expect(described_class.faults('duo' => { 'local' => 'NOTES.md' }))
      .to eq(['patterns: duo.local must have {name} one time'])
  end

  it 'says a local path with {name} two times' do
    expect(described_class.faults('duo' => { 'local' => 'a/{name}/{name}.md' }))
      .to eq(['patterns: duo.local must have {name} one time'])
  end

  it 'says an entry that is not a map' do
    expect(described_class.faults('duo' => 5))
      .to eq(['patterns: duo is not a map'])
  end

  it 'says a block that is not a map' do
    expect(described_class.faults(5)).to eq(['patterns: is not a map'])
  end

  it 'says a name that is a command word' do
    expect(described_class.faults('skill' => { 'claude' => 'x' }))
      .to eq(['patterns: skill is a command word'])
  end

  it 'says a name that is the global command word' do
    expect(described_class.faults('global' => { 'claude' => 'x' }))
      .to eq(['patterns: global is a command word'])
  end

  it 'says nothing for a config fork, fork is a pattern word' do
    expect(described_class.faults('fork' => { 'local' => 'L-{name}.md' }))
      .to eq([])
  end

  it 'says a name that is the help command word' do
    expect(described_class.faults('help' => { 'claude' => 'x' }))
      .to eq(['patterns: help is a command word'])
  end

  it 'says nothing for a good block' do
    expect(described_class.faults('duo' => { 'claude' => 'CLAUDE.md' }))
      .to eq([])
  end

  it 'says nothing for no block' do
    expect(described_class.faults(nil)).to eq([])
  end
end
