require 'fileutils'
require 'open3'
require 'tmpdir'

RSpec.describe Eli::Template do
  describe '.sections' do
    def fresh(code)
      lib = File.expand_path('../../lib', __dir__)
      args = [RbConfig.ruby, '-I', lib, '-r', 'eli/template', '-e', code]
      Open3.capture2e(*args).first
    end

    it 'gives the section names in order, loaded alone' do
      out = fresh('puts Eli::Template.sections("local")')
      expect(out.split).to eq(%w[Locals Riley Todo Plans Cards Rules])
    end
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
    expect(template.checks)
      .to include(
        'lines' => 200,
        'bullets' => { 'mark' => '-', 'max' => 7, 'chars' => 255 }
      )
    expect(template.checks).not_to have_key('regions')
  end

  describe 'a user section' do
    def strict(section)
      described_class.new('global', Eli::Checks, section).checks
    end

    it 'overrides one number and keeps the other limits' do
      expect(strict('bullets' => { 'max' => 9 })['bullets'])
        .to eq('mark' => '-', 'max' => 9, 'chars' => 255)
    end

    it 'sets the regions with their own limits' do
      regions = { 'Moon' => { 'bullets' => { 'max' => 2 } } }
      expect(strict('regions' => regions)['regions'])
        .to eq('Moon' => { 'bullets' => { 'max' => 2 } })
    end

    it 'raises for a key that is not a limit' do
      expect { strict('bullets' => { 'maxx' => 9 }) }
        .to raise_error(Eli::Error, '.eli.yml global.bullets.maxx: unknown key')
    end

    it 'raises for a file key' do
      expect { strict('file' => '~/x.md') }
        .to raise_error(Eli::Error, '.eli.yml global.file: unknown key')
    end

    it 'raises for a section that is not a map' do
      expect { strict(5) }
        .to raise_error(Eli::Error, '.eli.yml global: wants a map')
    end

    it 'raises for regions that is not a map' do
      expect { strict('regions' => 5) }
        .to raise_error(Eli::Error, '.eli.yml global.regions: wants a map')
    end

    it 'raises for a limit that is not a number' do
      expect { strict('bullets' => { 'max' => 'nine' }) }
        .to raise_error(
          Eli::Error, '.eli.yml global.bullets.max: wants a number'
        )
    end
  end

  it 'accepts both shipped templates' do
    expect { described_class.new('global') }.not_to raise_error
    expect { described_class.new('pr', Eli::Pr::Rules) }.not_to raise_error
  end

  describe 'unknown keys' do
    let(:dir) { Dir.mktmpdir }

    before { stub_const('Eli::Template::DIR', dir) }

    after { FileUtils.remove_entry(dir) }

    def build(text, name = 'global', schema = Eli::Checks)
      File.write(File.join(dir, "#{name}.yml"), text)
      described_class.new(name, schema)
    end

    it 'raises for a top key that eli does not know' do
      expect { build("file: ~/x.md\nbulets: 1\n") }
        .to raise_error(Eli::Error, 'global.yml bulets: unknown key')
    end

    it 'raises for a bullets key that eli does not know' do
      expect { build("file: ~/x.md\nbullets:\n  maxx: 7\n") }
        .to raise_error(Eli::Error, 'global.yml bullets.maxx: unknown key')
    end

    it 'raises for a region key that is not a region rule' do
      text = "file: ~/x.md\nregions:\n  Shortcuts:\n    max: 20\n"

      expect { build(text) }
        .to raise_error(
          Eli::Error, 'global.yml regions.Shortcuts.max: unknown key'
        )
    end

    it 'raises for a bullets key in a region' do
      text = "file: ~/x.md\nregions:\n  Shortcuts:\n" \
             "    bullets:\n      maxx: 20\n"

      expect { build(text) }
        .to raise_error(
          Eli::Error, 'global.yml regions.Shortcuts.bullets.maxx: unknown key'
        )
    end

    it 'raises for a done min key that eli does not know' do
      text = "branches: [main]\ndone:\n  min: { file: 50, lines: 2000 }\n"

      expect { build(text, 'pr', Eli::Pr::Rules) }
        .to raise_error(Eli::Error, 'pr.yml done.min.file: unknown key')
    end
  end

  describe 'wrong values' do
    let(:dir) { Dir.mktmpdir }

    before { stub_const('Eli::Template::DIR', dir) }

    after { FileUtils.remove_entry(dir) }

    def stored(name, text)
      File.write(File.join(dir, "#{name}.yml"), text)
      schema = name == 'pr' ? Eli::Pr::Rules : Eli::Checks
      described_class.new(name, schema)
    end

    [
      ['global', "file: ~/x.md\nbullets:\n", 'global.yml bullets: wants a map'],
      ['global', "file: ~/x.md\nlines:\n", 'global.yml lines: wants a number'],
      [
        'global', "file: ~/x.md\nlines: 1.5\n",
        'global.yml lines: wants a number'
      ],
      [
        'global', "file: ~/x.md\nbullets:\n  max: -1\n",
        'global.yml bullets.max: wants a number'
      ],
      [
        'global', "file: ~/x.md\nbullets:\n  mark: 3\n",
        'global.yml bullets.mark: wants a text'
      ],
      [
        'global', "file: ~/x.md\nlinks: nope\n",
        'global.yml links: wants exist'
      ],
      ['global', "file: 3\n", 'global.yml file: wants a text'],
      [
        'global', "file: ~/x.md\nregions: 3\n",
        'global.yml regions: wants a map'
      ],
      [
        'global', "file: ~/x.md\nregions:\n  Shortcuts: 3\n",
        'global.yml regions.Shortcuts: wants a map'
      ],
      [
        'global', "file: ~/x.md\nregions:\n  Shortcuts:\n    required: x\n",
        'global.yml regions.Shortcuts.required: wants true or false'
      ],
      [
        'global', "file: ~/x.md\nregions:\n  Shortcuts:\n    bullets:\n",
        'global.yml regions.Shortcuts.bullets: wants a map'
      ],
      [
        'global', "file: ~/x.md\nregions:\n  \"\": 3\n",
        'global.yml regions."": wants a map'
      ],
      ['global', "- a\n", 'global.yml: wants a map'],
      ['global', '', 'global.yml: wants a map'],
      ['pr', "branches: main\n", 'pr.yml branches: wants a list'],
      [
        'pr', "branches: [main]\ndone:\n  min: { files: x, lines: 2000 }\n",
        'pr.yml done.min.files: wants a number'
      ]
    ].each do |name, text, message|
      it "raises #{message.inspect}" do
        expect { stored(name, text) }.to raise_error(Eli::Error, message)
      end
    end

    it 'accepts a region with no value' do
      text = "file: ~/x.md\nregions:\n  Shortcuts:\n"
      expect { stored('global', text) }
        .not_to raise_error
    end

    it 'raises for a markdown template with no file' do
      template = stored('global', "lines: 200\n")

      expect { template.file }
        .to raise_error(Eli::Error, 'global.yml file: wants a text')
    end
  end
end
