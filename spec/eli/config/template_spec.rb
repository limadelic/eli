module Eli
  module Config
    RSpec.describe Template do
      let(:error) { Output::Error }
      subject(:template) do
        described_class.new('moon.yml', Claude::Global::Rules)
      end

      let(:base) { { 'mark' => '-', 'max' => 7 } }

      let(:shape) do
        {
          'file' => :text,
          'lines' => :number,
          'links' => 'exist',
          'branches' => :list,
          'bullets' => {
            'mark' => :text, 'max' => :number, 'chars' => :number
          },
          'sections' => :number,
          'steps' => :number,
          'regions' => {
            'Mars' => { 'required' => :bool },
            'Moon' => { 'bullets' => { 'max' => :number } },
            'Sol' => {}
          }
        }
      end

      let(:text) do
        <<~YAML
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
      end

      before do
        stub(Disk).read { text }
        stub(Claude::Global::Rules).keys { shape }
      end

      describe '.sections' do
        subject(:sections) { described_class.sections('moon.yml') }

        context 'with a sections key' do
          let(:text) { "sections:\n  Mars:\n  Moon:\n  Sol:\n" }

          it('gives the names') { expect(sections).to eq(%w[Mars Moon Sol]) }
        end

        context 'with no sections key' do
          let(:text) { "file: ~/moon.md\n" }

          it('gives no names') { expect(sections).to eq([]) }
        end

        context 'with a sections count and no names' do
          let(:text) { "file: ~/moon.md\nsections: 7\n" }

          it('gives no names') { expect(sections).to eq([]) }
        end
      end

      describe '#file' do
        it 'gives the file of the template' do
          expect(template.file).to eq('~/moon.md')
        end
      end

      describe '#text' do
        subject(:block) { template.text }

        let(:text) { "file: ~/moon.md\nbullets:\n  max: 7\nregions:\n  Sol:\n" }
        let(:wanted) do
          <<~YAML
            file: "~/moon.md"
            bullets:
              max: 7
            regions:
              Sol:
          YAML
        end

        it('gives the template as block yaml') { expect(block).to eq(wanted) }

        context 'with an open template' do
          let(:text) { "file: ~/moon.md\nopen: true\nregions:\n  Moon:\n" }
          let(:wanted) do
            <<~YAML
              file: "~/moon.md"
              regions:
                Moon:
              open: true
            YAML
          end

          it('gives open after the regions') { expect(block).to eq(wanted) }
        end
      end

      describe '#checks' do
        let(:text) { "file: ~/moon.md\nlines: 200\nbullets:\n  chars: 255\n" }

        it 'gives the lines' do
          expect(template.checks['lines']).to eq(200)
        end

        it 'gives the chars' do
          expect(template.checks['bullets']).to eq('chars' => 255)
        end

        context 'with a region limit and no top bullets' do
          let(:text) do
            "file: ~/moon.md\nregions:\n  Moon:\n    bullets:\n      max: 2\n"
          end

          let(:bullets) { template.checks['bullets'] }

          it 'gives the region its limit' do
            expect(template.limit('Moon', 'bullets', bullets)).to eq('max' => 2)
          end
        end
      end

      describe '#own?' do
        it 'is true for a region with its own bullets' do
          expect(template.own?('Moon', 'bullets')).to be(true)
        end

        it 'matches a region name without case' do
          expect(template.own?('MOON', 'bullets')).to be(true)
        end

        it 'is false for a region with no own bullets' do
          expect(template.own?('Sol', 'bullets')).to be(false)
        end

        it 'is false for no region name' do
          expect(template.own?(nil, 'bullets')).to be(false)
        end
      end

      describe '#limit' do
        subject(:limit) { template.limit(region, 'bullets', base) }

        context 'with a region that overrides a key' do
          let(:region) { 'Moon' }

          it 'overrides a limit key for its region' do
            expect(limit).to eq('mark' => '-', 'max' => 20)
          end
        end

        context 'with a region name in other case' do
          let(:region) { 'MOON' }

          it 'matches a region name without case' do
            expect(limit).to eq('mark' => '-', 'max' => 20)
          end
        end

        context 'with a region with no override' do
          let(:region) { 'Sol' }

          it 'keeps the file limits for a region with no override' do
            expect(limit).to eq(base)
          end
        end

        context 'with another region with no override' do
          let(:region) { 'Mars' }

          it 'keeps the file limits for another region with no override' do
            expect(limit).to eq(base)
          end
        end

        context 'with no region name' do
          let(:region) { nil }

          it 'keeps the file limits for no region name' do
            expect(limit).to eq(base)
          end
        end
      end

      describe 'a user section' do
        subject(:section) do
          described_class.new('moon.yml', Claude::Global::Rules, user)
        end

        context 'with a sections config over the template sections' do
          let(:text) { "file: ~/moon.md\nsections: 7\n" }
          let(:user) { { 'sections' => 2 } }

          it 'overrides the template sections' do
            expect(section.value('sections')).to eq(2)
          end
        end

        context 'with only steps over the template sections' do
          let(:text) { "file: ~/moon.md\nsections: 7\n" }
          let(:user) { { 'steps' => 1 } }

          it 'keeps the template sections' do
            expect(section.value('sections')).to eq(7)
          end
        end

        context 'with one number' do
          let(:user) { { 'bullets' => { 'max' => 9 } } }

          it 'overrides one number' do
            expect(section.checks['bullets']).to eq('mark' => '-', 'max' => 9)
          end
        end

        context 'with a top limit and a region that has its own limit' do
          subject(:limit) do
            section.limit('Moon', 'bullets', section.checks['bullets'])
          end

          let(:text) do
            "file: ~/moon.md\nbullets:\n  mark: \"-\"\n  max: 7\n" \
              "regions:\n  Moon:\n    bullets:\n      max: 20\n"
          end
          let(:user) { { 'bullets' => { 'max' => 9 } } }

          it 'drops the region limit for the user max' do
            expect(limit).to eq('mark' => '-', 'max' => 9)
          end
        end

        context 'with one number and the chars limit of the file' do
          subject(:bullets) { section.checks['bullets'] }

          let(:text) do
            "file: ~/moon.md\nbullets:\n  mark: \"-\"\n  max: 7\n  chars: 255\n"
          end
          let(:user) { { 'bullets' => { 'max' => 9 } } }

          it 'keeps the other limits' do
            expect(bullets).to eq('mark' => '-', 'max' => 9, 'chars' => 255)
          end
        end

        context 'with a key that is not regions' do
          subject(:limit) do
            section.limit('Moon', 'bullets', section.checks['bullets'])
          end

          let(:text) do
            "file: ~/moon.md\nbullets:\n  mark: \"-\"\n  max: 7\n" \
              "regions:\n  Moon:\n    bullets:\n      max: 20\n"
          end
          let(:user) { { 'lines' => 150 } }

          it 'keeps the region limit' do
            expect(limit).to eq('mark' => '-', 'max' => 20)
          end
        end

        context 'with only the mark of bullets' do
          subject(:limit) do
            section.limit('Moon', 'bullets', section.checks['bullets'])
          end

          let(:text) do
            "file: ~/moon.md\nbullets:\n  mark: \"-\"\n  max: 7\n" \
              "regions:\n  Moon:\n    bullets:\n      max: 20\n"
          end
          let(:user) { { 'bullets' => { 'mark' => '*' } } }

          it 'keeps the region limit' do
            expect(limit).to eq('mark' => '*', 'max' => 20)
          end
        end

        context 'with a chars limit for two sections' do
          let(:shape) do
            super().merge(
              'sections' => {
                'Todo' => { 'bullets' => { 'chars' => :number } },
                'Rules' => { 'bullets' => { 'chars' => :number } }
              }
            )
          end
          let(:text) do
            "file: ~/moon.md\nsections:\n  Todo:\n    bullets:\n" \
              "      chars: 200\n  Rules:\n    bullets:\n      chars: 200\n"
          end
          let(:user) do
            { 'sections' => { 'Todo' => { 'bullets' => { 'chars' => 150 } } } }
          end
          let(:expected) do
            {
              'Todo' => { 'bullets' => { 'chars' => 150 } },
              'Rules' => { 'bullets' => { 'chars' => 200 } }
            }
          end
          subject(:sections) { section.value('sections') }

          it('gives each section its chars') do
            expect(sections).to eq(expected)
          end
        end

        context 'with regions' do
          subject(:regions) { section.checks['regions'] }

          let(:user) do
            { 'regions' => { 'Moon' => { 'bullets' => { 'max' => 2 } } } }
          end

          it 'sets the regions' do
            expect(regions).to eq('Moon' => { 'bullets' => { 'max' => 2 } })
          end
        end

        context 'with a file key' do
          let(:user) { { 'file' => '~/x.md' } }
          let(:message) { '.eli.yml moon.file: unknown key' }

          it 'raises' do
            expect { section }.to raise_error(error, message)
          end
        end

        context 'with an open key' do
          let(:user) { { 'open' => true } }
          let(:message) { '.eli.yml moon.open: unknown key' }

          it 'raises' do
            expect { section }.to raise_error(error, message)
          end
        end

        context 'with a bullets key that is not a limit' do
          let(:user) { { 'bullets' => { 'maxx' => 9 } } }
          let(:message) { '.eli.yml moon.bullets.maxx: unknown key' }

          it 'raises' do
            expect { section }.to raise_error(error, message)
          end
        end

        context 'with a section that is not a map' do
          let(:user) { 5 }
          let(:message) { '.eli.yml moon: wants a map' }

          it 'raises' do
            expect { section }.to raise_error(error, message)
          end
        end

        context 'with regions that is not a map' do
          let(:user) { { 'regions' => 5 } }
          let(:message) { '.eli.yml moon.regions: wants a map' }

          it 'raises' do
            expect { section }.to raise_error(error, message)
          end
        end

        context 'with a limit that is not a number' do
          let(:user) { { 'bullets' => { 'max' => 'nine' } } }
          let(:message) { '.eli.yml moon.bullets.max: wants a number' }

          it 'raises' do
            expect { section }.to raise_error(error, message)
          end
        end
      end

      describe 'an open template' do
        context 'with regions' do
          let(:text) { "open: true\nregions:\n  Moon:\n" }

          it 'leaves the regions out of the checks' do
            expect(template.checks).not_to have_key('regions')
          end
        end
      end

      describe 'good values' do
        context 'with links that exist' do
          let(:text) { "links: exist\n" }

          it('accepts it') { expect { template }.not_to raise_error }
        end

        context 'with a list' do
          let(:text) { "branches: [main]\n" }

          it('accepts it') { expect { template }.not_to raise_error }
        end
      end

      describe 'unknown keys' do
        {
          "bulets: 1\n" => 'moon.yml bulets: unknown key',
          "bullets:\n  maxx: 7\n" => 'moon.yml bullets.maxx: unknown key',
          "regions:\n  Moon:\n    max: 20\n" =>
            'moon.yml regions.Moon.max: unknown key',
          "regions:\n  Moon:\n    bullets:\n      maxx: 20\n" =>
            'moon.yml regions.Moon.bullets.maxx: unknown key'
        }.each do |yaml, message|
          context message do
            let(:text) { yaml }

            it('raises') { expect { template }.to raise_error(error, message) }
          end
        end

        context 'with a done min key that is not known' do
          let(:shape) { { 'done' => { 'min' => { 'files' => :number } } } }
          let(:text) { "done:\n  min: { file: 50 }\n" }
          let(:message) { 'moon.yml done.min.file: unknown key' }

          it('raises') { expect { template }.to raise_error(error, message) }
        end
      end

      describe 'wrong values' do
        {
          "bullets:\n" => 'moon.yml bullets: wants a map',
          "links: nope\n" => 'moon.yml links: wants exist',
          "lines:\n" => 'moon.yml lines: wants a number',
          "lines: -1\n" => 'moon.yml lines: wants a number',
          "lines: 1.5\n" => 'moon.yml lines: wants a number',
          "file: 3\n" => 'moon.yml file: wants a text',
          "bullets:\n  mark: 3\n" => 'moon.yml bullets.mark: wants a text',
          "bullets:\n  max: -1\n" => 'moon.yml bullets.max: wants a number',
          "regions: 3\n" => 'moon.yml regions: wants a map',
          "regions:\n  Moon: 3\n" => 'moon.yml regions.Moon: wants a map',
          "regions:\n  Moon:\n    bullets: 3\n" =>
            'moon.yml regions.Moon.bullets: wants a map',
          "regions:\n  Mars:\n    required: x\n" =>
            'moon.yml regions.Mars.required: wants true or false',
          "branches: main\n" => 'moon.yml branches: wants a list',
          "regions:\n  \"\": 3\n" => 'moon.yml regions."": unknown key'
        }.each do |yaml, message|
          context message do
            let(:text) { yaml }

            it('raises') { expect { template }.to raise_error(error, message) }
          end
        end

        context 'with a region that has no value' do
          let(:text) { "regions:\n  Sol:\n" }

          it 'accepts it' do
            expect { template }.not_to raise_error
          end
        end

        context 'with a region with no name' do
          let(:shape) { { 'regions' => { '' => {} } } }
          let(:text) { "regions:\n  \"\": 3\n" }
          let(:message) { 'moon.yml regions."": wants a map' }

          it('raises') { expect { template }.to raise_error(error, message) }
        end

        context 'with a done min files that is not a number' do
          let(:shape) { { 'done' => { 'min' => { 'files' => :number } } } }
          let(:text) { "done:\n  min: { files: x }\n" }
          let(:message) { 'moon.yml done.min.files: wants a number' }

          it('raises') { expect { template }.to raise_error(error, message) }
        end

        context 'with no file' do
          let(:text) { "lines: 200\n" }
          let(:message) { 'moon.yml file: wants a text' }

          it 'raises for the file' do
            expect { template.file }.to raise_error(error, message)
          end
        end
      end
    end
  end
end
