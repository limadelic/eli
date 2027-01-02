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
      let(:step) do
        Object.new.tap do |object|
          stub(object).line { 6 }
          stub(object).text { text }
          stub(object).command? { false }
          stub(object).output { lines }
        end
      end
      let(:text) { 'say' }
      let(:lines) { [] }

      def out(line, text)
        Object.new.tap do |object|
          stub(object).line { line }
          stub(object).text { text }
        end
      end

      context 'when a step has a JSON key with a space' do
        let(:text) { 'the reply is {"ok": true}' }

        it 'reads it as raw JSON' do
          expect(found).to eq([[6, json]])
        end
      end

      context 'when an array holds a JSON key without a space' do
        let(:text) { '["a", {"b":1}]' }

        it 'reads it as raw JSON' do
          expect(found).to eq([[6, json]])
        end
      end

      context 'when a line has JSON and program code' do
        let(:text) { '{"a": 1} then sed -n 1p' }

        it 'reads it as raw JSON only' do
          expect(found).to eq([[6, json]])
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

      context 'when a step and an output have JSON' do
        let(:text) { 'the reply is {"ok": true}' }
        let(:lines) { [out(7, '{'), out(8, '"ok": true'), out(9, '}')] }

        it 'lists the lines of the output and of the step' do
          expect(described_class.new([scenario]).lines).to eq([7, 8, 9, 6])
        end
      end
    end
  end
end
