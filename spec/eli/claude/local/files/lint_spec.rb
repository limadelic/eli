module Eli
  module Claude
    module Local
      module Files
        RSpec.describe Lint do
          let(:path) { 'plans/mars/cut.md' }
          let(:scan) { Object.new }

          before do
            stub(described_class::Disk).read(path) { 'text' }
            stub(scan).offenses { [] }
          end

          {
            plan: 'plan',
            fork: 'fork'
          }.each do |file, name|
            context "with a #{file} file" do
              subject(:lint) { described_class.new(path, file) }

              before { mock(Scan).new('text', path:, file: name) { scan } }

              it('scans it with its file') { expect(lint.findings).to eq([]) }
            end
          end
        end
      end
    end
  end
end
