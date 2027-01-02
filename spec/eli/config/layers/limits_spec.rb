require_relative '../../../spec_helper'

module Eli
  module Config
    module Layers
      RSpec.describe Limits do
        let(:moon) { { 'Moon' => { 'chars' => 4 } } }
        let(:riley) { { 'Riley' => { 'chars' => 4 } } }
        let(:mark) { { 'Rules' => { 'mark' => '-' } } }
        let(:lower) { { 'Rules' => { 'chars' => 40, 'max' => 20 } } }
        let(:equal) { { 'Rules' => { 'chars' => 200 } } }
        let(:high) { { 'Rules' => { 'chars' => 300, 'max' => 60 } } }
        let(:text) { { 'Locals' => { 'max' => 'x' } } }
        let(:flags) { { 'local.Rules.chars' => 300, 'local.Rules.max' => 60 } }
        let(:wrong) { { 'local.Locals.max' => 'x' } }
        let(:plain) { { 'Rules' => 40 } }
        let(:near_plain) { { 'Rules' => 30 } }
        let(:mixed) { { 'Rules' => { 'mark' => '*', 'max' => 20 } } }
        let(:far) { { 'Rules' => { 'chars' => 40 } } }
        let(:near) { { 'Rules' => { 'max' => 20 } } }
        let(:joined) { { 'Rules' => { 'chars' => 40, 'max' => 20 } } }

        it('names an unknown section') do
          expect(described_class.unknown(moon)).to eq(['local.Moon.chars'])
        end
        it('names a limit of a section with none') do
          expect(described_class.unknown(riley)).to eq(['local.Riley.chars'])
        end
        it('names a limit that is not chars or max') do
          expect(described_class.unknown(mark)).to eq(['local.Rules.mark'])
        end
        it('takes a lower limit') do
          expect(described_class.invalid(lower)).to eq({})
        end
        it('takes a limit equal to the shipped one') do
          expect(described_class.invalid(equal)).to eq({})
        end
        it('flags a higher limit') do
          expect(described_class.invalid(high)).to eq(flags)
        end
        it('flags a limit that is not a number') do
          expect(described_class.invalid(text)).to eq(wrong)
        end
        it('flags a section that is not a map') do
          expect(described_class.invalid(plain)).to eq('local.Rules' => 40)
        end
        it('does not name that section unknown') do
          expect(described_class.unknown(plain)).to eq([])
        end
        it('joins the limits of two layers') do
          expect(described_class.join(far, near)).to eq(joined)
        end
        it('takes the nearest of two plain limits') do
          expect(described_class.join(plain, near_plain)).to eq('Rules' => 30)
        end
        it('takes the nearest when the far one is no map') do
          expect(described_class.join(40, near)).to eq(near)
        end
        it('keeps only the known limits') do
          expect(described_class.known(mixed)).to eq('Rules' => { 'max' => 20 })
        end
        it('reads no block') { expect(described_class.unknown(nil)).to eq([]) }
      end
    end
  end
end
