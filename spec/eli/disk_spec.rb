RSpec.describe Eli::Disk do
  it 'cleans a path with .. in it' do
    expect(described_class.clean('plans/moon/../cut.md')).to eq('plans/cut.md')
  end

  it 'drops the trailing slash of a path' do
    expect(described_class.clean('plans/moon/')).to eq('plans/moon')
  end

  it 'gives false for a file with a NUL in the path' do
    expect(described_class.file?("plans/moon/a\0b.md")).to eq(false)
  end

  it 'joins the parts of a path with a slash' do
    expect(described_class.join('plans', 'moon')).to eq('plans/moon')
  end

  it 'finds a NUL in a path' do
    expect(described_class.nul?("plans/a\0b.md")).to eq(true)
  end
end
