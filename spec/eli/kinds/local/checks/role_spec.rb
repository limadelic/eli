module Eli
  module Kinds
    module Local
      module Checks
        RSpec.describe Role do
          subject(:role) { described_class.new(nil, kind) }

          let(:kind) { 'core' }
          let(:text) { '- role: idol' }
          let(:ruled) { true }
          let(:row) { Object.new }
          let(:msg) { 'a role line needs eli local role' }
          let(:found) do
            role.hits([row]).map { |hit| [hit.line, hit.id, hit.text] }
          end

          before do
            stub(row).ruled? { ruled }
            stub(row).line { 2 }
            stub(row).text { text }
          end

          context 'in a core' do
            let(:text) { '- role: core' }

            it('flags a role line') do
              expect(found).to eq([[2, 'local/role', msg]])
            end

            context 'with a row that is not ruled' do
              let(:ruled) { false }

              it('leaves it') { expect(found).to eq([]) }
            end
          end

          context 'with a rule that is no role' do
            let(:text) { '- mars: moon' }

            it('leaves it') { expect(found).to eq([]) }
          end
        end
      end
    end
  end
end
