module Eli
  module Local
    module Checks
      module Plan
        RSpec.describe Cap do
          subject(:check) { described_class.new(nil) }

          let(:rules) { Object.new }
          let(:limits) { { '## Why' => { 'max' => 3 } } }
          let(:three) { Array.new(3) { |index| row(index + 2) } }
          let(:four) { three + [row(5)] }
          let(:flag) { [[5, 'plan/bullets', 'over 3 bullets']] }

          before do
            stub(Outline).new('plan') { rules }
            stub(rules).bulleted { limits }
          end

          def row(line, owner: '## Why')
            Local.row(line:, owner:, text: '- cut')
          end

          def found(list)
            check.hits(list).map { |hit| [hit.line, hit.id, hit.text] }
          end

          it('leaves three bullets') { expect(found(three)).to eq([]) }

          it('flags the fourth bullet') { expect(found(four)).to eq(flag) }

          it('leaves the rows of other sections') do
            expect(found(three + [row(5, owner: '## Steps')])).to eq([])
          end
        end
      end
    end
  end
end
