module Eli
  module Cukes
    RSpec.describe Legible do
      subject(:found) do
        described_class.new(scenarios).findings.map { |f| [f.line, f.text] }
      end

      let(:json) { 'raw JSON, write the words that the user reads' }
      let(:silent) { 'nothing is shown, add the output that proves it' }
      let(:long) { 'line 101 > 100, write a shorter one' }
      let(:twin) { 'same steps and output as line 4, show what is different' }

      def node(line, text)
        Object.new.tap do |object|
          stub(object).line { line }
          stub(object).text { text }
        end
      end

      def scenario(line, steps)
        node(line, '').tap do |object|
          stub(object).steps { steps }
          stub(object).background { false }
          stub(object).examples { [] }
        end
      end

      def step(line, text, output = [])
        node(line, text).tap do |object|
          stub(object).output { output }
          stub(object).command? { text.start_with?('> ') }
        end
      end

      def out(line, text) = node(line, text)

      context 'when a scenario has JSON output and a silent one follows' do
        let(:scenarios) do
          [
            scenario(4, [step(5, '> dude', [out(7, '{"a": 1}')])]),
            scenario(11, [step(12, '> dude')])
          ]
        end

        it 'sorts the findings by line' do
          expect(found).to eq([[7, json], [11, silent]])
        end
      end

      context 'when a line is over the limit and holds JSON' do
        let(:scenarios) do
          [scenario(4, [step(5, 'say', [out(6, "{\"a\": #{'b' * 100}")])])]
        end

        it 'gives the code finding and no long one' do
          expect(found).to eq([[6, json]])
        end
      end

      context 'when a step is over the limit' do
        let(:scenarios) { [scenario(4, [step(5, 'a' * 101)])] }

        it 'gives the long finding of the step' do
          expect(found).to eq([[5, long]])
        end
      end

      context 'when a line is at the limit' do
        let(:scenarios) { [scenario(4, [step(5, 'a' * 100)])] }

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end

      context 'when an output starts with an empty line' do
        let(:scenarios) do
          [scenario(4, [step(5, '> dude', [out(6, ''), out(7, 'ok')])])]
        end
        let(:blank) { 'empty line at the start of the output, cut it' }

        it 'gives the blank finding' do
          expect(found).to eq([[6, blank]])
        end
      end

      context 'when two scenarios repeat the same steps' do
        let(:scenarios) do
          [
            scenario(4, [step(5, '> dude', [out(6, 'ok')])]),
            scenario(8, [step(9, '> dude', [out(10, 'ok')])])
          ]
        end

        it 'gives the twin finding of the later one' do
          expect(found).to eq([[8, twin]])
        end
      end
    end
  end
end
