module Eli
  module Cukes
    RSpec.describe Blank do
      subject(:found) do
        described_class.new(scenarios).findings.map { |f| [f.line, f.text] }
      end

      let(:start) { 'empty line at the start of the output, cut it' }
      let(:finish) { 'empty line at the end of the output, cut it' }

      def node(line, text)
        Object.new.tap do |object|
          stub(object).line { line }
          stub(object).text { text }
        end
      end

      def step(output)
        Object.new.tap { |object| stub(object).output { output } }
      end

      def scenario(*output)
        Object.new.tap { |object| stub(object).steps { [step(output)] } }
      end

      def out(line, text) = node(line, text)

      context 'when the output starts with an empty line' do
        let(:scenarios) { [scenario(out(6, ''), out(7, 'ok'))] }

        it 'gives the line of the empty line' do
          expect(found).to eq([[6, start]])
        end
      end

      context 'when the output ends with an empty line' do
        let(:scenarios) { [scenario(out(6, 'ok'), out(7, ''))] }

        it 'gives the line of the empty line' do
          expect(found).to eq([[7, finish]])
        end
      end

      context 'when an empty line is inside the output' do
        let(:scenarios) { [scenario(out(6, 'ok'), out(7, ''), out(8, 'ok'))] }

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end

      context 'when the output has no line' do
        let(:scenarios) { [scenario] }

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end

      context 'when the output is one empty line' do
        let(:scenarios) { [scenario(out(5, ''))] }

        it 'gives the start only' do
          expect(found).to eq([[5, start]])
        end
      end

      context 'when the output is two empty lines' do
        let(:scenarios) { [scenario(out(5, ''), out(6, ''))] }

        it 'gives the start on the first and the end on the last' do
          expect(found).to eq([[5, start], [6, finish]])
        end
      end
    end
  end
end
