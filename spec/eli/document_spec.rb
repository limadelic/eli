RSpec.describe Eli::Document do
  def size(text)
    described_class.new(text, 'f').size
  end

  it 'counts the rows of a file' do
    expect(size("x\n" * 201)).to eq(201)
  end

  it 'counts a last row without a newline' do
    expect(size("x\n" * 200 + 'y')).to eq(201)
  end

  it 'counts a bare cr as a line end' do
    expect(size("x\r" * 201)).to eq(201)
  end

  it 'counts a crlf as one line end' do
    expect(size("x\r\n" * 200)).to eq(200)
  end

  it 'counts no rows in an empty file' do
    expect(size('')).to eq(0)
  end

  it 'keeps the label' do
    expect(described_class.new('', '~/f.md').label).to eq('~/f.md')
  end
end
