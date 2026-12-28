module Eli
  module Local
    module Checks
      RSpec.describe Lists do
        let(:names) { %w[core fork local] }
        let(:scan) do
          [
            Row.keyed, Row.keylen, Row.dupkey, Nodate, Nohuman, Swear, Cap,
            Row.linelen, Row.bullet, Row.index, Plans, Role, Gig, Shape
          ]
        end
        let(:shared) do
          [
            Row.keyed, Row.keylen, Row.linelen, Nodate, Nohuman, Swear,
            Row.dupkey, Cap
          ]
        end
        let(:listed) { names.flat_map { |name| described_class.list(name) } }

        def named(check)
          names.select { |name| described_class.list(name).include?(check) }
        end

        it 'lists every scan check but bullet, which has no rule text' do
          expect(scan - listed).to eq([Row.bullet])
        end

        it 'lists plans in fork only' do
          expect(named(Plans)).to eq(%w[fork])
        end

        it 'lists the role check in core, fork and local' do
          expect(named(Role)).to eq(%w[core fork local])
        end

        it 'lists the shape check in core and local' do
          expect(named(Shape)).to eq(%w[core local])
        end

        it 'lists the once check in core, fork and local' do
          expect(named(Once)).to eq(%w[core fork local])
        end

        it 'lists the row index check in core and local' do
          expect(named(Row.index)).to eq(%w[core local])
        end

        it 'lists the gig check in core, fork and local' do
          expect(named(Gig)).to eq(%w[core fork local])
        end

        it 'lists the fork check in fork and local' do
          expect(named(Fork)).to eq(%w[fork local])
        end

        it 'lists the shared checks in core, fork and local' do
          expect(shared.map { |check| named(check) }.uniq).to eq([names])
        end
      end
    end

    RSpec.describe Lists do
      let(:known) do
        %w[core fork local moon].map { |name| described_class.known?(name) }
      end

      it 'knows core, fork and local and no other name' do
        expect(known).to eq([true, true, true, false])
      end

      context 'with a rules object' do
        let(:rules) { Object.new }
        let(:expected) { Checks.list('fork').map { |check| check.rule(rules) } }

        before do
          stub(rules).words { 3 }
          stub(rules).bulleted do
            { '## Todo' => { 'chars' => 200, 'max' => 10 } }
          end
        end

        it 'gives the rule of each check of a list' do
          expect(described_class.rules('fork', rules)).to eq(expected)
        end
      end
    end
  end
end
