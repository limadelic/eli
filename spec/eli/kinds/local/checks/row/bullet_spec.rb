module Eli
  module Kinds
    module Local
      module Checks
        module Row
          RSpec.describe Bullet do
            let(:rules) { Object.new }
            let(:row) { Object.new }
            let(:findings) { described_class.new(rules).findings([row]) }

            before do
              stub(rules).bulleted { { '## Todo' => { 'mark' => '-' } } }
              stub(row).owner { '## Todo' }
              stub(row).line { 2 }
            end

            [['*', '* must be -'], ['1.', '1. must be -']].each do |mark, text|
              context "with a todo row marked #{mark}" do
                before { stub(row).mark { mark } }

                it 'flags it at its line' do
                  expect(findings.map(&:text)).to eq([text])
                end
              end
            end
          end
        end
      end
    end
  end
end
