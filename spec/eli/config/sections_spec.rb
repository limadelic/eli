module Eli
  module Config
    RSpec.describe Sections do
      describe '.local' do
        subject(:sections) { described_class.local }

        it 'gives the names of the local template' do
          expect(sections.names).to eq(%w[Locals Riley Todo Plans Cards Rules])
        end

        it('is closed') { expect(sections.open?).to be(false) }

        it 'gives the bullets of a list section' do
          expect(sections.bullets('Todo')).to include('max' => 10)
        end

        it 'gives the max of the Rules list' do
          expect(sections.bullets('Rules')).to include('max' => 50)
        end

        it 'is nil for a section that is not a list' do
          expect(sections.bullets('Riley')).to be_nil
        end

        it 'is nil for a name the template does not have' do
          expect(sections.bullets('Nope')).to be_nil
        end
      end
    end
  end
end
