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

    context 'with a module line and no end' do
      let(:text) { "module Eli\nclass A\n" }

      it 'keeps the lines after the module line' do
        expect(lines).to eq(['class A'])
      end
    end

    context 'with repeated lines' do
      subject(:tally) { described_class.new("a\nb\na\n").tally }

      it 'counts each line' do
        expect(tally).to eq('a' => 2, 'b' => 1)
      end
    end
  end
end
