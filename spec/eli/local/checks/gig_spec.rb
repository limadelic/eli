RSpec.describe Eli::Local::Checks::Gig do
  subject(:gig) { described_class.new(nil, kind) }

  let(:kind) { 'core' }
  let(:text) { '- gig: sol' }
  let(:row) { Object.new }
  let(:msg) { 'a fork has no gig' }
  let(:found) { gig.hits([row]).map { |hit| [hit.line, hit.id, hit.text] } }

  before do
    stub(row).ruled? { true }
    stub(row).line { 2 }
    stub(row).text { text }
  end

  context 'in a fork' do
    let(:kind) { 'fork' }

    it('flags a gig line') { expect(found).to eq([[2, 'local/gig', msg]]) }

    context 'with no gig line' do
      let(:text) { '- moon: main lane' }

      it('leaves it') { expect(found).to eq([]) }
    end
  end

  context 'in a core' do
    it('leaves a gig line') { expect(found).to eq([]) }
  end
end
