require 'tmpdir'

RSpec.describe Eli::Utf8 do
  it 'raises on a file that starts with a UTF-16 mark' do
    Dir.mktmpdir do |dir|
      %w[UTF-16LE UTF-16BE].each do |enc|
        path = File.join(dir, "moon-#{enc}.md")
        File.binwrite(path, "\uFEFFmoon".encode(enc))

        expect { described_class.read(path) }
          .to raise_error(Eli::Wide, "#{path} is not UTF-8")
      end
    end
  end

  it 'reads a UTF-16 mark in the middle of a file as before' do
    Dir.mktmpdir do |dir|
      path = File.join(dir, 'moon.md')
      File.binwrite(path, "a\xFF\xFEb".b)

      expect(described_class.read(path)).to eq("a\uFFFD\uFFFDb")
    end
  end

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

  it 'shows a null byte as \0' do
    expect(described_class.show("a\0b")).to eq('a\0b')
  end

  it 'shows a control byte as \xNN' do
    expect(described_class.show("a\e")).to eq('a\x1b')
  end

  it 'shows a delete byte as \x7f' do
    expect(described_class.show("a\x7f")).to eq('a\x7f')
  end

  it 'leaves a tab and a newline as they are' do
    expect(described_class.show("a\tb\n")).to eq("a\tb\n")
  end

  it 'leaves an accent and an emoji as they are' do
    expect(described_class.show('café 🎉')).to eq('café 🎉')
  end
end
