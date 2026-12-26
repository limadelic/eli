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

  it 'does not know a word that is not a pattern' do
    expect(described_class.known?('moon')).to be(false)
  end
end
