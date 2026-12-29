module Eli
  module Kinds
    module Local
      RSpec.describe Checks::Plan::Steps do
        subject(:check) { described_class.new(nil) }

        let(:rules) { Object.new }
        let(:flag) do
          [[2, 'plan/steps', 'a step is a checkbox, use "- [ ] "']]
        end

        before do
          stub(Checks::Plan::Outline).new('plan') { rules }
          stub(rules).boxed { ['## Steps'] }
        end

        def row(text, owner: '## Steps')
          Row.new(line: 2, text:, owner:)
        end

        def found(text, owner: '## Steps')
          hits = check.hits([row(text, owner:)])
          hits.map { |hit| [hit.line, hit.id, hit.text] }
        end

        it('leaves an open box') { expect(found('- [ ] cut')).to eq([]) }

        it('leaves a done box') { expect(found('- [x] cut')).to eq([]) }

        it('flags no box') { expect(found('- cut')).to eq(flag) }

        it('flags a capital X') { expect(found('- [X] cut')).to eq(flag) }

        it('flags a box with no space') do
          expect(found('- [] cut')).to eq(flag)
        end

        it('flags a box with no text') { expect(found('- [ ]')).to eq(flag) }

        it('leaves a row of another section') do
          expect(found('- cut', owner: '## Why')).to eq([])
        end

        it('leaves a row that is no bullet') do
          expect(found('moon')).to eq([])
        end
      end
    end
  end
end
