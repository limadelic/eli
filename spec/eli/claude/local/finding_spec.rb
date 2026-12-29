module Eli
  module Claude
    module Local
      RSpec.describe Finding do
        let(:finding) { Finding.new(line: 3, id: 'local/role', text: 'bad') }

        it('shows it') { expect(finding.at('a')).to eq('a:3 local/role bad') }
      end
    end
  end
end
