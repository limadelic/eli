require_relative '../../../../lib/eli/pr/moves/body'

module Eli
  RSpec.describe Pr::Moves::Body do
    subject(:lines) { described_class.new(text).lines }

    context 'with blank lines and spaces' do
      let(:text) { "  a \n\n  b\n" }

      it 'strips each line and drops the blank ones' do
        expect(lines).to eq(%w[a b])
      end
    end

    context 'with a module and its ends' do
      let(:text) { <<~RUBY }
        module Eli
          module Pr
            class A
              def x
              end
            end
          end
        end
      RUBY

      it 'drops each module line and as many ends at the bottom' do
        expect(lines).to eq(['class A', 'def x', 'end', 'end'])
      end
    end
  end
end
