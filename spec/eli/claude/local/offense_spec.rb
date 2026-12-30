module Eli
  module Claude
    module Local
      RSpec.describe Offense do
        let(:offense) { Offense.new(line: 3, id: 'local/role', text: 'bad') }

        it('shows it') { expect(offense.cite('a')).to eq('a:3 local/role bad') }
      end
    end
  end
end
