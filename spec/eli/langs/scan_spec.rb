require_relative '../../../lib/eli/langs/scan'

module Eli
  module Langs
    RSpec.describe Scan do
      Disk = Config::Disk

      subject(:findings) { described_class.new('/dir', 'a.pl').findings }

      before do
        stub(Disk).file?('/dir/a.pl') { true }
        stub(Disk).symlink?('/dir/a.pl') { false }
        stub(Disk).bytes('/dir/a.pl') { '' }
      end

      it 'marks an empty file by its extension' do
        expect(findings).to eq(['a.pl:1 perl, write it in ruby'])
      end
    end
  end
end
