RSpec.describe Eli::Checks::Lines do
  def faults(text, max)
    document = Eli::Document.new(text, 'f')
    described_class.new(document, max).faults
  end

  it 'gives no faults at the max' do
    expect(faults("x\n" * 200, 200)).to eq([])
  end

  it 'gives a fault over the max' do
    expect(faults("x\n" * 201, 200)).to eq(['f:201 lines 201 > 200'])
  end

  it 'takes the max from its value' do
    expect(faults("x\n" * 3, 2)).to eq(['f:3 lines 3 > 2'])
  end
end
