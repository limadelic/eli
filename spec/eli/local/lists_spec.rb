module Eli
  module Local
    RSpec.describe Lists do
      let(:lists) { checks::Lists::LISTS }
      let(:checks) { Checks }
      let(:listed) { lists.values.flatten.uniq }
      let(:known) do
        %w[core fork local moon].map { |name| described_class.known?(name) }
      end

      def named(check)
        lists.select { |_, all| all.include?(check) }.keys
      end

      it 'lists every scan check but bullet, which has no rule text' do
        expect(checks::Picks::CHECKS - listed).to eq([checks::Row::Bullet])
      end

      it 'lists plans in fork only' do
        expect(named(checks::Plans)).to eq(%w[fork])
      end

      it 'lists the role check in core, fork and local' do
        expect(named(checks::Role)).to eq(%w[core fork local])
      end

      it 'lists the shape check in core and local' do
        expect(named(checks::Shape)).to eq(%w[core local])
      end

      it 'lists the once check in core, fork and local' do
        expect(named(checks::Once)).to eq(%w[core fork local])
      end

      it 'lists the row index check in core and local' do
        expect(named(checks::Row::Index)).to eq(%w[core local])
      end

      it 'lists the gig check in core, fork and local' do
        expect(named(checks::Gig)).to eq(%w[core fork local])
      end

      it 'lists the fork check in fork and local' do
        expect(named(checks::Fork)).to eq(%w[fork local])
      end

      Eli::Local::Checks::Lists::SHARED.each do |check|
        it "lists #{check} in core, fork and local" do
          expect(named(check)).to eq(%w[core fork local])
        end
      end

      it 'knows core, fork and local and no other name' do
        expect(known).to eq([true, true, true, false])
      end

      context 'with a rules object' do
        let(:rules) { Object.new }
        let(:expected) { lists.fetch('fork').map { |check| check.rule(rules) } }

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
