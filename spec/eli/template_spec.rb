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

  it 'accepts both shipped templates' do
    expect { described_class.new('global') }.not_to raise_error
    expect { described_class.new('pr', Eli::Pr::Rules) }.not_to raise_error
  end

  describe 'unknown keys' do
    let(:dir) { Dir.mktmpdir }

    before { stub_const('Eli::Template::DIR', dir) }

    after { FileUtils.remove_entry(dir) }

    def template_with(text, name = 'global', schema = Eli::Checks)
      File.write(File.join(dir, "#{name}.yml"), text)
      described_class.new(name, schema)
    end

    it 'raises for a top key that eli does not know' do
      expect { template_with("file: ~/x.md\nbulets: 1\n") }
        .to raise_error(Eli::Error, 'global.yml bulets: unknown key')
    end

    it 'raises for a bullets key that eli does not know' do
      expect { template_with("file: ~/x.md\nbullets:\n  maxx: 7\n") }
        .to raise_error(Eli::Error, 'global.yml bullets.maxx: unknown key')
    end

    it 'raises for a region key that is not a region rule' do
      text = "file: ~/x.md\nregions:\n  Shortcuts:\n    max: 20\n"

      expect { template_with(text) }
        .to raise_error(Eli::Error, 'global.yml regions.Shortcuts.max: unknown key')
    end

    it 'raises for a bullets key in a region' do
      text = "file: ~/x.md\nregions:\n  Shortcuts:\n    bullets:\n      maxx: 20\n"

      expect { template_with(text) }.to raise_error(
        Eli::Error, 'global.yml regions.Shortcuts.bullets.maxx: unknown key'
      )
    end

    it 'raises for a done min key that eli does not know' do
      text = "branches: [main]\ndone:\n  min: { file: 50, lines: 2000 }\n"

      expect { template_with(text, 'pr', Eli::Pr::Rules) }
        .to raise_error(Eli::Error, 'pr.yml done.min.file: unknown key')
    end
  end
end
