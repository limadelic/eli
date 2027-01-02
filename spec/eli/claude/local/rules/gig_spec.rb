module Eli
  module Claude
    module Local
      module Rules
        RSpec.describe Gig do
          subject(:gig) { described_class.new(nil, file) }

          let(:file) { 'core' }
          let(:text) { '- gig: sol' }
          let(:ruled) { true }
          let(:row) { Object.new }
          let(:msg) { 'a fork has no gig line, cut it' }
          let(:found) do
            gig.offenses([row]).map(&:to_a)
          end

          before do
            stub(row).ruled? { ruled }
            stub(row).line { 2 }
            stub(row).text { text }
          end

          context 'in a fork' do
            let(:file) { 'fork' }

            it('flags a gig line') do
              expect(found).to eq([[2, 'local/gig', msg]])
            end

            context 'with no gig line' do
              let(:text) { '- moon: main lane' }

              it('leaves it') { expect(found).to eq([]) }
            end

            context 'with a row that is not ruled' do
              let(:ruled) { false }

              it('leaves it') { expect(found).to eq([]) }
            end
          end

          context 'in a core' do
            it('leaves a gig line') { expect(found).to eq([]) }
          end
        end
      end
    end
  end
end
