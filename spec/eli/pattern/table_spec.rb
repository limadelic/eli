require_relative '../../spec_helper'

RSpec.describe Eli::Pattern::Table do
  it 'lists the files of solo in pattern order' do
    expect(described_class.of('solo')).to eq(
      [
        [:claude, 'CLAUDE.md'],
        [:skill, '.claude/skills/{name}/SKILL.md'],
        [:agent, '.claude/agents/{name}.md']
      ]
    )
  end

  it 'lists the files of idol in pattern order' do
    expect(described_class.of('idol')).to eq(
      [
        [:claude, 'CLAUDE.md'],
        [:agent, '.claude/agents/{name}.md']
      ]
    )
  end

  it 'knows idol as a pattern word' do
    expect(described_class.known?('idol')).to be(true)
  end

  it 'knows solo as a pattern word' do
    expect(described_class.known?('solo')).to be(true)
  end

  it 'knows fork as a pattern word' do
    expect(described_class.known?('fork')).to be(true)
  end

  it 'lists the local of fork' do
    expect(described_class.of('fork')).to eq(
      [[:local, 'CLAUDE.local.{name}.md']]
    )
  end

  it 'gives the local of a config fork over the built-in one' do
    names = { 'fork' => { 'local' => 'L-{name}.md' } }
    expect(described_class.of('fork', names)).to eq([[:local, 'L-{name}.md']])
  end

  it 'does not know a word that is not a pattern' do
    expect(described_class.known?('moon')).to be(false)
  end

  it 'knows a word that a config names' do
    expect(described_class.known?('duo', { 'duo' => {} })).to be(true)
  end

  it 'gives the rows that a config names in its order' do
    names = { 'duo' => { 'claude' => 'CLAUDE.md', 'agent' => 'a/{name}.md' } }
    expect(described_class.of('duo', names)).to eq(
      [[:claude, 'CLAUDE.md'], [:agent, 'a/{name}.md']]
    )
  end

  it 'gives the rows of a config name over the built-in word' do
    names = { 'solo' => { 'claude' => 'NOTES.md' } }
    expect(described_class.of('solo', names)).to eq([[:claude, 'NOTES.md']])
  end
end
