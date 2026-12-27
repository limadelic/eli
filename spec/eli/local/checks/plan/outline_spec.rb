RSpec.describe Eli::Local::Checks::Plan::Outline do
  subject(:bulleted) { described_class.new('moon').bulleted }

  let(:bullets) { { 'max' => 3, 'chars' => 200 } }

  before { stub(Eli::Template).data('moon') { data } }

  context 'with bullets in a section' do
    let(:data) { { 'sections' => { 'Mars' => { 'bullets' => bullets } } } }
    let(:want) { { '## Mars' => bullets } }

    it('gives the bullets by owner') { expect(bulleted).to eq(want) }
  end

  context 'with a section and no bullets' do
    let(:data) { { 'sections' => { 'Sol' => nil } } }

    it('gives no bullets') { expect(bulleted).to eq({}) }
  end
end
