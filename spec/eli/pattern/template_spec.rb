require_relative '../../spec_helper'

RSpec.describe Eli::Pattern::Template do
  it 'makes the name slot a capture of one or more characters' do
    expect(described_class.new('{name}.md').regex).to eq(/\A(.+)\.md\z/)
  end

  it 'matches a file of the template' do
    expect(described_class.new('{name}.md').match?('nova.md')).to eq(true)
  end

  it 'does not match a file of another shape' do
    expect(described_class.new('{name}.md').match?('nova.txt')).to eq(false)
  end

  it 'does not match a file that goes on past the template' do
    expect(described_class.new('{name}.md').match?('nova.mdx')).to eq(false)
  end

  it 'does not match an empty name' do
    expect(described_class.new('{name}.md').match?('.md')).to eq(false)
  end

  it 'gives the text of the name slot' do
    expect(described_class.new('{name}.md').name('nova.md')).to eq('nova')
  end

  it 'takes the name at the end of a template' do
    expect(described_class.new('L-{name}').name('L-nova')).to eq('nova')
  end

  it 'gives nil for a file that does not match' do
    expect(described_class.new('{name}.md').name('nova.txt')).to eq(nil)
  end

  it 'reads a dot in the template as a literal dot' do
    expect(described_class.new('{name}.md').match?('novaxmd')).to eq(false)
  end

  it 'matches a template without a slot to its own name' do
    expect(described_class.new('CLAUDE.md').match?('CLAUDE.md')).to eq(true)
  end

  it 'leaves the folder of the template out of the match' do
    expect(described_class.new('dir/{name}.md').match?('nova.md')).to eq(true)
  end
end
