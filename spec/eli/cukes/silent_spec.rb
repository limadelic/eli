module Eli
  module Cukes
    RSpec.describe Silent do
      subject(:found) do
        described_class.new(scenarios).findings.map { |f| [f.line, f.text] }
      end

      let(:text) { 'nothing is shown, add the output that proves it' }
      let(:scenarios) { [scenario(4, steps)] }

      def node(line, text)
        Object.new.tap do |object|
          stub(object).line { line }
          stub(object).text { text }
        end
      end

      def scenario(line, steps, background = false)
        node(line, '').tap do |object|
          stub(object).steps { steps }
          stub(object).background { background }
        end
      end

      def step(line, text, output = [])
        node(line, text).tap do |object|
          stub(object).output { output }
          stub(object).command? { text.start_with?('> ') }
        end
      end

      def shown(line, text) = node(line, text)

      context 'when a scenario has a command with no output' do
        let(:steps) { [step(5, '> dude minion')] }

        it 'gives the line of the scenario' do
          expect(found).to eq([[4, text]])
        end
      end

      context 'when a command has output' do
        let(:steps) { [step(5, '> dude minion', [shown(6, 'ok')])] }

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end

      context 'when one of two commands has output' do
        let(:steps) do
          [step(5, '> dude minion', [shown(6, 'ok')]), step(8, '> ls')]
        end

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end

      context 'when a background has a command with no output' do
        let(:scenarios) { [scenario(4, [step(5, '> dude minion')], true)] }

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end

      context 'when a scenario has no command' do
        let(:steps) { [step(5, 'the user is glad')] }

        it 'gives no finding' do
          expect(found).to eq([])
        end
      end
    end
  end
end
