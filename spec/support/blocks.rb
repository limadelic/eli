module Eli
  module Claude
    module Md
      Blocks = Reader::Blocks

      RSpec.shared_context 'with blocks' do
        let(:blocks_class) { Blocks }
      end
    end
  end
end
