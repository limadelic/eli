RSpec.describe Eli::Local::Lint do
  let(:file) { 'plans/mars/cut.md' }
  let(:scan) { Object.new }

  before do
    stub(Eli::Utf8).read(file) { 'text' }
    stub(scan).hits { [] }
  end

  {
    plan: 'plan',
    fork: 'fork'
  }.each do |kind, name|
    context "with a #{kind} file" do
      subject(:lint) { described_class.new(file, kind) }

      before { mock(Eli::Local::Scan).new('text', file:, kind: name) { scan } }

      it('scans it with its kind') { expect(lint.hits).to eq([]) }
    end
  end
end
