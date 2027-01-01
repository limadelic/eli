module Eli
  module Cukes
    module Dsl
      RSpec.describe Files do
        let(:files) { described_class.new('/no/such/dir') }

        def walk = files.walk('features', '.rb')

        it 'walks a folder that is not there as no files' do
          expect(walk).to eq([])
        end

        it 'does not mark a folder that is not there as unread' do
          expect { walk }.not_to change(files, :unread)
        end
      end
    end
  end
end
