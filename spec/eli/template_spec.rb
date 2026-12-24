RSpec.describe Eli::Template do
  it 'exists for a template in the templates folder' do
    expect(described_class.exist?('global')).to be true
  end

  it 'does not exist for an unknown name' do
    expect(described_class.exist?('nope')).to be false
  end

  it 'does not exist for a name with a slash or a dot' do
    expect(described_class.exist?('../global')).to be false
    expect(described_class.exist?('a/b')).to be false
  end

  it 'gives the file and the checks of a template' do
    template = described_class.new('global')

    expect(template.file).to eq('~/.claude/CLAUDE.md')
    expect(template.checks).to eq(
      'lines' => 200,
      'bullets' => { 'mark' => '-', 'max' => 7, 'chars' => 255 }
    )
  end
end
