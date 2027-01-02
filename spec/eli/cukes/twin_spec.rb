module Eli
  module Cukes
    RSpec.describe Twin do
      subject(:found) do
        described_class.new(scenarios).findings.map { |f| [f.line, f.text] }
      end

      let(:text) { 'same steps and output as line 4, show what is different' }
      let(:shown) { [out(6, 'ok')] }

      def node(line, text)
        Object.new.tap do |object|
          stub(object).line { line }
          stub(object).text { text }
        end
      end

      def scenario(line, steps, background = false, rows = [])
        node(line, '').tap do |object|
          stub(object).steps { steps }
          stub(object).background { background }
          stub(object).examples { rows }
        end
      end

      def step(line, text, output = [])
        node(line, text).tap do |object|
          stub(object).output { output }
          stub(object).command? { text.start_with?('> ') }
        end
      end

      def out(line, text) = node(line, text)

      context 'when two scenarios have the same steps and output' do
        let(:scenarios) do
          [
            scenario(4, [step(5, '> dude', shown)]),
            scenario(9, [step(10, '> dude', shown)])
          ]
        end

        it 'gives the later one the line of the earlier' do
          expect(found).to eq([[9, text]])
        end
      end

      context 'when the output differs' do
        let(:scenarios) do
          [
            scenario(4, [step(5, '> dude', shown)]),
            scenario(9, [step(10, '> dude')])
          ]
        end

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end

      context 'when three scenarios are the same' do
        let(:scenarios) do
          [
            scenario(4, [step(5, '> dude', shown)]),
            scenario(9, [step(10, '> dude', shown)]),
            scenario(14, [step(15, '> dude', shown)])
          ]
        end

        it 'gives each later one the line of the first' do
          expect(found).to eq([[9, text], [14, text]])
        end
      end

      context 'when two outlines have the same steps and other examples' do
        let(:scenarios) do
          [
            scenario(4, [step(5, 'Given <x>', shown)], false, ['1']),
            scenario(9, [step(10, 'Given <x>', shown)], false, ['2'])
          ]
        end

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end

      context 'when a background has the same steps as a scenario' do
        let(:scenarios) do
          [
            scenario(4, [step(5, '> dude', shown)]),
            scenario(9, [step(10, '> dude', shown)], true)
          ]
        end

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end

      context 'when the same scenarios are silent' do
        let(:scenarios) do
          [scenario(4, [step(5, '> dude')]), scenario(9, [step(10, '> dude')])]
        end

        it 'gives no twin finding' do
          expect(found).to eq([])
        end
      end
    end
  end
end
