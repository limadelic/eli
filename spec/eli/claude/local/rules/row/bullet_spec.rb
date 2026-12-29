module Eli
  module Claude
    module Local
      module Rules
        module Row
          RSpec.describe Bullet do
            let(:texts) { Object.new }
            let(:row) { Object.new }
            let(:offenses) { described_class.new(texts).offenses([row]) }

            before do
              stub(texts).bulleted { { '## Todo' => { 'mark' => '-' } } }
              stub(row).owner { '## Todo' }
              stub(row).line { 2 }
            end

            [['*', '* must be -'], ['1.', '1. must be -']].each do |mark, text|
              context "with a todo row marked #{mark}" do
                before { stub(row).mark { mark } }

                it 'flags it at its line' do
                  expect(offenses.map(&:text)).to eq([text])
                end
              end
            end
          end
        end
      end
    end
  end
end
