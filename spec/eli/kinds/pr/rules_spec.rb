module Eli
  module Kinds
    RSpec.describe Pr::Rules do
      subject(:rules) { described_class.new(template) }

      let(:template) { Object.new }
      let(:max) { { 'files' => 20, 'lines' => 600 } }
      let(:min) { { 'files' => 10, 'lines' => 300 } }

      before do
        stub(template).value('branches') { %w[main wip sol] }
        stub(template).value('done', 'max') { max }
        stub(template).value('done', 'min') { min }
      end

      it 'reads the branches' do
        expect(rules.branches).to eq(%w[main wip sol])
      end

      it 'reads the max' do
        expect(rules.max).to eq('files' => 20, 'lines' => 600)
      end

      it 'reads the min' do
        expect(rules.min).to eq('files' => 10, 'lines' => 300)
      end
    end
  end
end
