module Eli
  module Claude
    module Local
      RSpec.describe Lint do
        let(:file) { 'plans/mars/cut.md' }
        let(:scan) { Object.new }

        before do
          stub(described_class::Utf8).read(file) { 'text' }
          stub(scan).findings { [] }
        end

        {
          plan: 'plan',
          fork: 'fork'
        }.each do |kind, name|
          context "with a #{kind} file" do
            subject(:lint) { described_class.new(file, kind) }

            before { mock(Scan).new('text', file:, kind: name) { scan } }

            it('scans it with its kind') { expect(lint.findings).to eq([]) }
          end
        end
      end
    end
  end
end
