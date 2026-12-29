module Eli
  module Kinds
    module Local
      module Checks
        module Plan
          RSpec.describe Picks do
            subject(:all) { described_class.new(rules, 'plan', file, text).all }

            let(:rules) { Object.new }
            let(:text) { '## Plans' }
            let(:file) { nil }
            let(:check) { Object.new }

            before do
              mock(Shape).new(rules, 'plan', file) { check }
              mock(Bullet).new(rules, 'plan', file) { check }
              mock(Cap).new(rules, 'plan', file) { check }
              mock(Linelen).new(rules, 'plan', file) { check }
              mock(Steps).new(rules, 'plan', file) { check }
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
