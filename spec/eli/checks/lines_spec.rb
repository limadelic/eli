RSpec.describe Eli::Checks::Lines do
  def faults(text, max)
    document = Eli::Md::Document.new(text)
    found = described_class.new(document, max).faults
    found.map { |fault| [fault.line, fault.region, fault.text] }
  end

  it 'gives no faults at the max' do
    expect(faults("x\n" * 200, 200)).to eq([])
  end

  it 'gives a fault over the max' do
    expect(faults("x\n" * 201, 200)).to eq([[201, nil, 'lines 201 > 200']])
  end

  it 'takes the max from its value' do
    expect(faults("x\n" * 3, 2)).to eq([[3, nil, 'lines 3 > 2']])
  end
end
