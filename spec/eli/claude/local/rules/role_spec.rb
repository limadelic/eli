module Eli
  module Claude
    module Local
      module Rules
        RSpec.describe Role do
          subject(:role) { described_class.new(nil, file) }

          let(:file) { 'core' }
          let(:text) { '- role: idol' }
          let(:ruled) { true }
          let(:row) { Object.new }
          let(:msg) do
            'only an idol or core has a role line, ' \
              'check it with eli local role'
          end
          let(:found) do
            role.offenses([row]).map(&:to_a)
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
