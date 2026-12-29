module Eli
  module Claude
    module Local
      RSpec.describe Row do
        it 'is a heading when it starts with hashes' do
          expect(described_class.new(text: '## sol').heading?).to be(true)
        end

        it 'is not a heading when the hashes are not followed by a space' do
          expect(described_class.new(text: '#sol').heading?).to be(false)
        end

        it 'is ruled when it starts with a dash and a space' do
          expect(described_class.new(text: '- sol').ruled?).to be(true)
        end

        it 'is not ruled when it starts with a star' do
          expect(described_class.new(text: '* sol').ruled?).to be(false)
        end
      end
    end
  end
end
