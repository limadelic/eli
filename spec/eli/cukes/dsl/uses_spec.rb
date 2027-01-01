module Eli
  module Cukes
    module Dsl
      RSpec.describe Uses do
        Disk = Config::Disk

        let(:text) do
          "Feature: a\n\n  Scenario: b\n" \
            "    Given x\n    Then the output is ok\n"
        end

        before do
          stub(Features).new('/dir') do
            stub!.files('features') { ['features/a.feature'] }
          end
          stub(Disk).read('/dir/features/a.feature') { text }
        end

        subject(:found) do
          described_class.new('/dir', 'features').of(pattern).map do |f|
            [f.file, f.line, f.text]
          end
        end

        context 'with a pattern that a step matches' do
          let(:pattern) { '^the output is (.+)$' }

          it 'names the cuke line' do
            expect(found).to eq([['features/a.feature', 5, 'the output is ok']])
          end
        end

        context 'with a pattern that no step matches' do
          let(:pattern) { '^nothing$' }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with a pattern that is not a regex' do
          let(:pattern) { 'a [b' }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with a string with a parameter' do
          let(:text) do
            "Feature: a\n\n  Scenario: b\n    Then the count is 3\n"
          end
          let(:pattern) { '"the count is {int}"' }

          it('names the cuke line') do
            expect(found).to eq([['features/a.feature', 4, 'the count is 3']])
          end
        end

        context 'with a string that is a part of a line' do
          let(:text) do
            "Feature: a\n\n  Scenario: b\n    Then the page shows x\n"
          end
          let(:pattern) { '"the page"' }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with a regex with a flag' do
          let(:text) do
            "Feature: a\n\n  Scenario: b\n    Then THE OUTPUT IS ok\n"
          end
          let(:pattern) { '/the output is (.+)$/i' }

          it 'names the cuke line' do
            expect(found).to eq([['features/a.feature', 4, 'THE OUTPUT IS ok']])
          end
        end
      end
    end
  end
end
