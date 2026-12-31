module Eli
  module Cukes
    RSpec.describe Json do
      subject(:found) do
        described_class.new([scenario]).findings.map { |f| [f.line, f.text] }
      end

      let(:json) { 'raw JSON, write the words that the user reads' }
      let(:scenario) do
        Object.new.tap { |object| stub(object).steps { [step] } }
      end
      let(:step) { Object.new.tap { |object| stub(object).output { lines } } }

      def out(line, text)
        Object.new.tap do |object|
          stub(object).line { line }
          stub(object).text { text }
        end
      end

      context 'when an output is an object over several lines' do
        let(:lines) { [out(7, '{'), out(8, '"ok": true'), out(9, '}')] }

        it 'gives one finding at the first line' do
          expect(found).to eq([[7, json]])
        end
      end

      context 'when an array starts after an empty line' do
        let(:lines) do
          [out(7, ''), out(8, '['), out(9, '"a": 1'), out(10, ']')]
        end

        it 'gives one finding at the first line' do
          expect(found).to eq([[8, json]])
        end
      end

      context 'when JSON starts after lines of text' do
        let(:lines) { [out(7, 'Result'), out(8, '{'), out(9, '"ok": true')] }

        it 'gives one finding at the line where the JSON starts' do
          expect(found).to eq([[8, json]])
        end
      end

      context 'when brackets start lines of text and a ruby hash' do
        let(:lines) do
          [
            out(7, '[ok] done'),
            out(8, '{name}'),
            out(9, '- item'),
            out(10, '{ "a" => 1 }')
          ]
        end

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end

      context 'when an output starts with a key but no bracket' do
        let(:lines) { [out(7, 'status'), out(8, '"ok": true')] }

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end

      context 'when an output starts with a bracket and has no key' do
        let(:lines) { [out(7, '{'), out(8, 'ok')] }

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end
    end
  end
end
