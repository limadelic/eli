RSpec.describe Eli::Region do
  it 'keeps its name' do
    expect(described_class.new('Mars').name).to eq('Mars')
  end

  it 'has no name before the first heading' do
    expect(described_class.new(nil).name).to be_nil
  end

  it 'starts with no bullets' do
    expect(described_class.new('Mars').bullets).to eq([])
  end
end
