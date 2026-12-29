module Eli
  module Claude
    module Local
      RSpec.describe Key do
        subject(:found) { described_class.of(text) }

        let(:text) do
          '- "Keep the main thing first, and the lanes: it is the riley."'
        end

        it('is no key for a riley quote with a colon') do
          expect(found).to be_nil
        end

        {
          '- cuke scope: look at venus' => 'cuke scope',
          '- names-dashes: one' => 'names-dashes',
          '- ci.watch: one' => 'ci.watch',
          '- Moon: one' => 'Moon',
          '- 2025-12-21 10:30: words' => '2025-12-21 10:30',
          "- kld: say\u2028it clean" => 'kld',
          '- a:b: words' => nil
        }.each do |text, key|
          it("reads #{key.inspect} from #{text.inspect}") do
            expect(described_class.of(text)).to eq(key)
          end
        end
      end
    end
  end
end
