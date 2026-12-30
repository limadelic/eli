module Eli
  module Claude
    module Md
      RSpec.describe Bullet do
        let(:bullet) { described_class.new(4, '-', 2, 'a') }

        it 'keeps its line, mark and depth' do
          expect([bullet.line, bullet.mark, bullet.depth]).to eq([4, '-', 2])
        end

        it 'has its text' do
          expect(bullet.text).to eq('a')
        end

        let(:joined) do
          bullet.add('b')
          bullet.add('c')
          bullet.text
        end
        it 'joins each added line with one space' do
          expect(joined).to eq('a b c')
        end
      end
    end
  end
end
