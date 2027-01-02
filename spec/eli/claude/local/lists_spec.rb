module Eli
  module Claude
    module Local
      RSpec.describe Lists do
        let(:lists) { described_class::LISTS }
        let(:listed) { lists.values.flatten.uniq }
        let(:known) do
          %w[core fork local moon].map { |name| described_class.known?(name) }
        end

        def named(check)
          lists.select { |_, all| all.include?(check) }.keys
        end

        it 'lists every scan check but bullet, which has no rule text' do
          expect(Rules::CHECKS - listed).to eq([Rules::Row::Bullet])
        end

        it 'lists plans in fork only' do
          expect(named(Rules::Refs)).to eq(%w[fork])
        end

        it 'lists the role check in core, fork and local' do
          expect(named(Rules::Role)).to eq(%w[core fork local])
        end

        it 'lists the shape check in core and local' do
          expect(named(Rules::Shape)).to eq(%w[core local])
        end

        it 'lists the once check in core, fork and local' do
          expect(named(Rules::Once)).to eq(%w[core fork local])
        end

        it 'lists the row index check in core and local' do
          expect(named(Rules::Row::Index)).to eq(%w[core local])
        end

        it 'lists the gig check in core, fork and local' do
          expect(named(Rules::Gig)).to eq(%w[core fork local])
        end

        it 'lists the fork check in fork and local' do
          expect(named(Rules::Fork)).to eq(%w[fork local])
        end

        described_class::SHARED.each do |check|
          it "lists #{check} in core, fork and local" do
            expect(named(check)).to eq(%w[core fork local])
          end
        end

        it 'knows core, fork and local and no other name' do
          expect(known).to eq([true, true, true, false])
        end

        context 'with a rules object' do
          let(:texts) { Object.new }
          let(:expected) do
            lists.fetch('fork').map { |check| check.rule(texts) }
          end

          before do
            stub(texts).words { 3 }
            stub(texts).hiding(['## Locals', '# Locals']) { texts }
            stub(texts).bulleted do
              { '## Todo' => { 'chars' => 200, 'max' => 10 } }
            end
          end

          it 'gives the rule of each check of a list' do
            expect(described_class.rules('fork', texts)).to eq(expected)
          end
        end

        it 'leaves the locked sections out of the fork rules' do
          expect(described_class.rules('fork').grep(/Locals/)).to eq([])
        end
      end
    end
  end
end
