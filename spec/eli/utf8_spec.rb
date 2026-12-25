RSpec.describe Eli::Utf8 do
  it 'reads bytes as UTF-8 whatever the locale' do
    expect(described_class.of("caf\u00e9".b)).to eq('café')
  end

  it 'scrubs a bad byte' do
    expect(described_class.of("a\xFFb".b)).to eq("a\uFFFDb")
  end

  it 'leaves the text it is given as it was' do
    text = "caf\u00e9".b
    described_class.of(text)

    expect(text.encoding).to eq(Encoding::BINARY)
  end
end
