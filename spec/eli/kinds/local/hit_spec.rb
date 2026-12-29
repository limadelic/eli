module Eli
  module Kinds
    module Local
      RSpec.describe Hit do
        let(:hit) { Hit.new(line: 3, id: 'local/role', text: 'bad') }

        it('shows a hit') { expect(hit.at('a')).to eq('a:3 local/role bad') }
      end
    end
  end
end
