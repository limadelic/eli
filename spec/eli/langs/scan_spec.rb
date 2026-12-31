require_relative '../../../lib/eli/langs/scan'

module Eli
  module Langs
    RSpec.describe Scan do
      subject(:findings) { described_class.new('/dir', 'a.pl').findings }

      let(:disk) { described_class.const_get(:Disk) }

      before do
        stub(disk).file?('/dir/a.pl') { true }
        stub(disk).symlink?('/dir/a.pl') { false }
        stub(disk).bytes('/dir/a.pl') { '' }
      end

      it 'marks an empty file by its extension' do
        expect(findings).to eq(['a.pl:1 perl, write it in ruby'])
      end
    end
  end
end
