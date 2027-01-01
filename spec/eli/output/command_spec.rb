module Eli
  RSpec.describe Output::Command do
    subject(:status) { described_class.run(['bash', '-n', '-c', line]).last }

    context 'with a line that a shell parses' do
      let(:line) { 'dude otter off' }

      it { expect(status.success?).to be(true) }
    end

    context 'with a line that no shell parses' do
      let(:line) { 'Agent(x, model haiku)' }

      it { expect(status.success?).to be(false) }
    end

    context 'with a program that is not there' do
      subject(:result) { described_class.run(['no-such-program-eli']) }

      it { expect(result.last.success?).to be(false) }
    end
  end
end
