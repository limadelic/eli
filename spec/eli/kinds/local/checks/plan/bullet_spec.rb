module Eli
  module Kinds
    module Local
      RSpec.describe Checks::Plan::Bullet do
        subject(:check) { described_class.new(nil) }

        let(:rules) { Object.new }
        let(:limits) { { '## Why' => { 'mark' => '-' } } }
        let(:flag) { [[4, 'plan/bullets', 'bullet * must be -']] }

        before do
          stub(Checks::Plan::Outline).new('plan') { rules }
          stub(rules).bulleted { limits }
        end

        def row(mark, owner: '## Why')
          Row.new(line: 4, owner:, mark:)
        end

        def found(list)
          check.hits(list).map { |hit| [hit.line, hit.id, hit.text] }
        end

        it('leaves a dash') { expect(found([row('-')])).to eq([]) }

        it('flags a star') { expect(found([row('*')])).to eq(flag) }

        it('leaves a star in a section with no limits') do
          expect(found([row('*', owner: '## Mars')])).to eq([])
        end
      end
    end
  end
end
