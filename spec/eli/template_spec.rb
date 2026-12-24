require 'fileutils'
require 'tmpdir'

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

  describe '#limit' do
    let(:dir) { Dir.mktmpdir }
    let(:base) { { 'mark' => '-', 'max' => 7 } }

    before do
      File.write(File.join(dir, 'moon.yml'), <<~YAML)
        file: ~/moon.md
        bullets:
          mark: "-"
          max: 7
        regions:
          Mars:
            required: true
          Moon:
            bullets:
              max: 20
          Sol:
      YAML
      stub_const('Eli::Template::DIR', dir)
    end

    after { FileUtils.remove_entry(dir) }

    def limit(name)
      described_class.new('moon').limit(name, 'bullets', base)
    end

    it 'overrides a limit key by key for its region' do
      expect(limit('Moon')).to eq('mark' => '-', 'max' => 20)
    end

    it 'matches a region name without case' do
      expect(limit('MOON')).to eq('mark' => '-', 'max' => 20)
    end

    it 'keeps the limits of the file for a region with no override' do
      expect(limit('Mars')).to eq(base)
      expect(limit('Sol')).to eq(base)
    end

    it 'keeps the limits of the file for a region with no name' do
      expect(limit(nil)).to eq(base)
    end
  end

  it 'gives the file and the checks of a template' do
    template = described_class.new('global')

    expect(template.file).to eq('~/.claude/CLAUDE.md')
    expect(template.checks).to include(
      'lines' => 200,
      'bullets' => { 'mark' => '-', 'max' => 7, 'chars' => 255 }
    )
    expect(template.checks['regions']).to include(
      'Core rules' => { 'required' => true },
      'Shortcuts' => { 'bullets' => { 'max' => 20 } }
    )
  end
end
