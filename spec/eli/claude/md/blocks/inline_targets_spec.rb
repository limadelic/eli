require_relative '../../../../spec_helper'

module Eli
  module Claude
    module Md
      RSpec.describe Blocks::Inline do
        let(:got) { described_class.targets('mars [moon](sol)') }

        it 'gives the target and its offset' do
          expect(got).to eq([['sol', 5]])
        end

        it 'gives the target of a link inside emphasis' do
          expect(described_class.targets('*[moon](sol)*')).to eq([['sol', 1]])
        end

        it 'gives no target for an image' do
          expect(described_class.targets('![moon](sol)')).to eq([])
        end

        it 'gives no target for a link in a code span' do
          expect(described_class.targets('`[moon](sol)`')).to eq([])
        end
      end
    end
  end
end
