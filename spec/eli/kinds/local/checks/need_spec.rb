module Eli
  module Kinds
    module Local
      module Checks
        RSpec.describe Need do
          subject(:need) { described_class.new(key) }

          let(:key) { 'role' }
          let(:rows) { [row('## Rules', 1), row('- mars: moon', 2)] }
          let(:found) do
            need.hits(rows).map { |hit| [hit.line, hit.id, hit.text] }
          end
          let(:role) do
            'needs a role line, add "- role: <words>" to "## Rules"'
          end
          let(:gig) { 'needs a gig line, add "- gig: <words>" to "## Rules"' }

          def row(text, line)
            found = Object.new
            fields = {
              line:, text:, ruled?: text[0] == '-', heading?: text[0] == '#'
            }
            fields.each { |name, value| stub(found, name).returns(value) }
            found
          end

          it('needs a role line') do
            expect(found).to eq([[1, 'local/role', role]])
          end

          context 'with a core role line' do
            let(:rows) { [row('## Rules', 1), row('- role: core', 2)] }

            it('leaves it') { expect(found).to eq([]) }
          end

          context 'with an idol role line' do
            let(:rows) { [row('## Rules', 1), row('- role: idol', 2)] }

            it('leaves it') { expect(found).to eq([]) }
          end

          context 'with only a heading' do
            let(:rows) { [row('# mars', 1)] }

            it('leaves it') { expect(found).to eq([]) }
          end

          context 'with a locals heading' do
            let(:rows) { [row('# Locals', 1), row('- main lane here', 3)] }

            it('needs a role line') do
              expect(found).to eq([[1, 'local/role', role]])
            end
          end

          context 'in gig mode' do
            let(:key) { 'gig' }

            it('needs a gig line') do
              expect(found).to eq([[1, 'local/gig', gig]])
            end

            context 'with a solo gig line' do
              let(:rows) do
                [
                  row('## Rules', 1),
                  row('- gig: solo', 2),
                  row('- moon: main lane', 3)
                ]
              end

              it('leaves it') { expect(found).to eq([]) }
            end

            context 'with only a heading' do
              let(:rows) { [row('# mars', 1)] }

              it('leaves it') { expect(found).to eq([]) }
            end

            context 'with a heading that has content' do
              let(:rows) { [row('# mars', 1), row('', 2)] }

              it('needs a gig line') do
                expect(found).to eq([[1, 'local/gig', gig]])
              end
            end

            context 'with a locals heading' do
              let(:rows) { [row('# Locals', 1), row('- main lane here', 3)] }

              it('needs a gig line') do
                expect(found).to eq([[1, 'local/gig', gig]])
              end
            end
          end
        end
      end
    end
  end
end
