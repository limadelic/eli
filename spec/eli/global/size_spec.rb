RSpec.describe Eli::Global::Size do
  def lines(text)
    described_class.new(text, 'f').lines
  end

  it 'gives no lines at 200 lines' do
    expect(lines("x\n" * 200)).to eq([])
  end

  it 'gives one line at 201 lines' do
    expect(lines("x\n" * 201)).to eq(['f:201 size 201 > 200'])
  end

  it 'counts a last row without a newline' do
    expect(lines("x\n" * 200 + 'y')).to eq(['f:201 size 201 > 200'])
  end

  it 'counts a bare cr as a line end, as numbered.js does' do
    expect(lines("x\r" * 201)).to eq(['f:201 size 201 > 200'])
  end

  it 'counts a crlf as one line end' do
    expect(lines("x\r\n" * 200)).to eq([])
  end

  it 'gives no lines for an empty file' do
    expect(lines('')).to eq([])
  end
end
