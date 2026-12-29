module Eli
  module Claude
    module Local
      module Rules
        module Plan
          RSpec.describe Picks do
            subject(:all) { described_class.new(texts, 'plan', file, text).all }

            let(:texts) { Object.new }
            let(:text) { '## Plans' }
            let(:file) { nil }
            let(:check) { Object.new }

            before do
              mock(Shape).new(texts, 'plan', file) { check }
              mock(Bullet).new(texts, 'plan', file) { check }
              mock(Cap).new(texts, 'plan', file) { check }
              mock(Linelen).new(texts, 'plan', file) { check }
              mock(Steps).new(texts, 'plan', file) { check }
              mock(Size).new(text) { check }
            end

            it('builds the five plan checks and the size check') do
              expect(all.size).to eq(6)
            end
          end
        end
      end
    end
  end
end
