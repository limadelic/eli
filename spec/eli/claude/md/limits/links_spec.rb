module Eli
  module Claude
    module Md
      module Limits
        RSpec.describe Links do
          subject(:check) { described_class.new(document, 'exist') }

          let(:document) { Object.new }
          let(:folder) { '/notes' }
          let(:links) { [] }
          let(:disk) { [] }

          before do
            stub(document).folder { folder }
            stub(document).links { links }
            stub(described_class::Disk).exist? { |path| disk.include?(path) }
          end

          def link(target, line = 1, region = nil)
            Link.new(line, region, target)
          end

          def found
            check.findings.map do |found|
              [found.line, found.region, found.text]
            end
          end

          it 'gives no finding without links' do
            expect(found).to eq([])
          end

          context 'with a link to a missing file' do
            let(:links) { [link('moon.md', 2, 'Pro')] }

            it 'gives a finding on its line and region' do
              expect(found).to eq([[2, 'Pro', 'link moon.md is not there']])
            end
          end

          context 'with a link before any heading' do
            let(:links) { [link('moon.md')] }

            it 'gives a finding with no region' do
              expect(found).to eq([[1, nil, 'link moon.md is not there']])
            end
          end

          context 'with a link to a file that is there' do
            let(:links) { [link('moon.md')] }
            let(:disk) { ['/notes/moon.md'] }

            it 'gives no finding' do
              expect(found).to eq([])
            end
          end

          context 'with links to a file and a folder ' \
                  'in the folder of the file' do
            let(:links) { [link('sol/notes.md'), link('sol/')] }
            let(:disk) { ['/notes/sol/notes.md', '/notes/sol/'] }

            it 'gives no finding' do
              expect(found).to eq([])
            end
          end

          context 'with a link to the parent folder' do
            let(:links) { [link('../')] }
            let(:disk) { ['/notes/../'] }

            it 'gives no finding' do
              expect(found).to eq([])
            end
          end

          context 'with a folder link with a slash to a file' do
            let(:links) { [link('notes.md/')] }
            let(:disk) { ['/notes/notes.md'] }

            it 'gives a finding' do
              expect(found).to eq([[1, nil, 'link notes.md/ is not there']])
            end
          end

          context 'with a link to a folder that is not there' do
            let(:links) { [link('sol/')] }

            it 'gives a finding' do
              expect(found).to eq([[1, nil, 'link sol/ is not there']])
            end
          end

          context 'with an anchor on a link to a file that is there' do
            let(:links) { [link('moon.md#part')] }
            let(:disk) { ['/notes/moon.md'] }

            it 'gives no finding' do
              expect(found).to eq([])
            end
          end

          context 'with a query on a link to a missing file' do
            let(:links) { [link('moon.md?x=1')] }

            it 'gives a finding on the file only' do
              expect(found).to eq([[1, nil, 'link moon.md is not there']])
            end
          end

          context 'with an anchor only' do
            let(:links) { [link('#part')] }

            it 'gives no finding' do
              expect(found).to eq([])
            end
          end

          context 'with a web link and a mail link' do
            let(:links) do
              [link('https://example.com/x'), link('mailto:a@b.c')]
            end

            it 'gives no finding' do
              expect(found).to eq([])
            end
          end

          context 'with an absolute path and a home path' do
            let(:links) { [link('/etc/nothing'), link('~/nothing.md')] }

            it 'gives no finding' do
              expect(found).to eq([])
            end
          end

          context 'with two links to missing files on a line' do
            let(:links) { [link('x.md'), link('y.md')] }
            let(:missing) do
              ['link x.md is not there', 'link y.md is not there']
            end

            it 'gives a finding for each link' do
              expect(found).to eq(missing.map { |text| [1, nil, text] })
            end
          end

          context 'with a percent escape in the target' do
            let(:links) { [link('my%20notes.md')] }
            let(:disk) { ['/notes/my notes.md'] }

            it 'gives no finding' do
              expect(found).to eq([])
            end
          end

          context 'with a percent escaped null byte in the target' do
            let(:links) { [link('a%00b.md')] }

            it 'gives a finding' do
              expect(found).to eq([[1, nil, 'link a%00b.md is not there']])
            end
          end

          context 'with a link to a missing file in a footnote' do
            let(:links) { [link('moon.md', 3)] }

            it 'gives a finding on its line' do
              expect(found).to eq([[3, nil, 'link moon.md is not there']])
            end
          end

          context 'with a target in angle brackets with a space' do
            let(:links) { [link('my file.md')] }

            it 'gives a finding with the space in the name' do
              expect(found).to eq([[1, nil, 'link my file.md is not there']])
            end
          end

          context 'with a badge image inside a web link' do
            let(:links) { [link('https://example.com')] }

            it 'gives no finding' do
              expect(found).to eq([])
            end
          end

          context 'with a skill dir link to a file that is there' do
            let(:folder) { '/skills/link' }
            let(:links) { [link('${CLAUDE_SKILL_DIR}/notes.md')] }
            let(:disk) { ['/skills/link/SKILL.md', '/skills/link/notes.md'] }

            it 'gives no finding' do
              expect(found).to eq([])
            end
          end

          context 'with a skill dir link to a missing file' do
            let(:folder) { '/skills/link' }
            let(:links) { [link('${CLAUDE_SKILL_DIR}/pluto.md')] }
            let(:disk) { ['/skills/link/SKILL.md'] }
            let(:text) { 'link ${CLAUDE_SKILL_DIR}/pluto.md is not there' }

            it 'gives a finding with the name as written' do
              expect(found).to eq([[1, nil, text]])
            end
          end

          context 'with a plugin root link to a file that is there' do
            let(:folder) { '/plugins/p/skill' }
            let(:links) { [link('${CLAUDE_PLUGIN_ROOT}/notes.md')] }
            let(:disk) { ['/plugins/p/.claude-plugin', '/plugins/p/notes.md'] }

            it 'gives no finding' do
              expect(found).to eq([])
            end
          end

          context 'with a plugin root link to a missing file' do
            let(:folder) { '/plugins/p/skill' }
            let(:links) { [link('${CLAUDE_PLUGIN_ROOT}/pluto.md')] }
            let(:disk) { ['/plugins/p/.claude-plugin'] }
            let(:text) { 'link ${CLAUDE_PLUGIN_ROOT}/pluto.md is not there' }

            it 'gives a finding with the name as written' do
              expect(found).to eq([[1, nil, text]])
            end
          end

          context 'with a skill dir link and no SKILL.md above it' do
            let(:links) { [link('${CLAUDE_SKILL_DIR}/moon.md')] }
            let(:disk) { ['/notes/moon.md'] }
            let(:text) { 'link ${CLAUDE_SKILL_DIR}/moon.md is not there' }

            it 'gives a finding as written' do
              expect(found).to eq([[1, nil, text]])
            end
          end
        end
      end
    end
  end
end
