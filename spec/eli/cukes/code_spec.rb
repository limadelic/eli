module Eli
  module Cukes
    RSpec.describe Code do
      subject(:found) do
        described_class.new([row]).findings.map { |f| [f.line, f.text] }
      end

      let(:command) { false }
      let(:row) do
        Object.new.tap do |node|
          stub(node).line { 3 }
          stub(node).text { text }
          stub(node).command { command }
        end
      end
      let(:json) { 'raw JSON, write the words that the user reads' }
      let(:program) { 'program code, write a command with a plain name' }

      context 'when a step has a JSON key with a space' do
        let(:text) { 'the reply is {"ok": true}' }

        it 'reads it as raw JSON' do
          expect(found).to eq([[3, json]])
        end
      end

      context 'when an array holds a JSON key without a space' do
        let(:text) { '["a", {"b":1}]' }

        it 'reads it as raw JSON' do
          expect(found).to eq([[3, json]])
        end
      end

      context 'when a step runs perl with a flag' do
        let(:tongue) { 'perl' }
        let(:text) { "we run #{tongue} -e \"print 1\"" }

        it 'reads it as program code' do
          expect(found).to eq([[3, program]])
        end
      end

      context 'when an output runs awk with a quote' do
        let(:text) { "awk '{print}' file" }

        it 'reads it as program code' do
          expect(found).to eq([[3, program]])
        end
      end

      context 'when an output runs xargs with a flag' do
        let(:text) { 'xargs -0 rm' }

        it 'reads it as program code' do
          expect(found).to eq([[3, program]])
        end
      end

      context 'when an output runs ruby with -e' do
        let(:text) { 'ruby -e "p 1"' }

        it 'reads it as program code' do
          expect(found).to eq([[3, program]])
        end
      end

      context 'when an output runs python with -c' do
        let(:tongue) { 'python' }
        let(:text) { "#{tongue} -c \"print(1)\"" }

        it 'reads it as program code' do
          expect(found).to eq([[3, program]])
        end
      end

      context 'when an output has a command substitution' do
        let(:text) { 'the date is $(date)' }

        it 'reads it as program code' do
          expect(found).to eq([[3, program]])
        end
      end

      context 'when a command has a pipe' do
        let(:text) { '> ls | wc -l' }
        let(:command) { true }

        it 'reads it as program code' do
          expect(found).to eq([[3, program]])
        end
      end

      context 'when a command has an and' do
        let(:text) { '> make && make test' }
        let(:command) { true }

        it 'reads it as program code' do
          expect(found).to eq([[3, program]])
        end
      end

      context 'when a prose step has a pipe' do
        let(:text) { 'the list is a | b' }

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end

      context 'when a line has JSON and program code' do
        let(:text) { '{"a": 1} then sed -n 1p' }

        it 'reads it as raw JSON only' do
          expect(found).to eq([[3, json]])
        end
      end

      context 'when a line is plain' do
        let(:text) { 'the user sees the reply' }

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end
    end
  end
end
