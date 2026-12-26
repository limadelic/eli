RSpec.describe Eli::Local::Reader::Inline do
  it 'gives the plain words of emphasis' do
    expect(described_class.plain('*mars* moon')).to eq('mars moon')
  end

  it 'gives the words of a code span' do
    expect(described_class.plain('`mars`')).to eq('mars')
  end

  it 'gives the text of a link' do
    expect(described_class.plain('[mars](moon)')).to eq('mars')
  end

  it 'counts all the characters of a target with two words' do
    text = '[text](two words)'
    expect(described_class.plain(text)).to eq(text)
  end

  it 'gives the text of a link with a title' do
    expect(described_class.plain('[mars](moon.md "title")')).to eq('mars')
  end

  it 'gives the text of a link with a single quoted title' do
    expect(described_class.plain("[mars](moon.md 'title')")).to eq('mars')
  end

  it 'gives the text of a link with a parenthesis title' do
    expect(described_class.plain('[mars](moon.md (title))')).to eq('mars')
  end

  it 'gives the text of a link to a target in angle brackets' do
    expect(described_class.plain('[mars](<two words.md>)')).to eq('mars')
  end

  it 'gives the text of a link with an empty target' do
    expect(described_class.plain('[mars]()')).to eq('mars')
  end

  it 'counts all the characters of a target with one bracket pair' do
    text = '[mars](moon(sol).md)'
    expect(described_class.plain(text)).to eq(text)
  end

  it 'gives no words for an image' do
    expect(described_class.plain('![mars](moon)')).to eq('')
  end

  it 'gives the label words without the emphasis' do
    expect(described_class.words('**mars** [moon](sol)')).to eq(' ')
  end

  it 'reads an entity as its character' do
    expect(described_class.plain('mars &amp; moon')).to eq('mars & moon')
  end

  it 'keeps the stars of a call that are no emphasis' do
    text = 'call foo(*args, **kwargs) now'
    expect(described_class.plain(text)).to eq(text)
  end

  it 'drops the two single stars of a pair of globs' do
    expect(described_class.plain('run rm src/*.rb and src/**/*.js'))
      .to eq('run rm src/.rb and src/**/.js')
  end

  it 'keeps a star that opens no emphasis' do
    expect(described_class.plain('mars *moon sol*')).to eq('mars moon sol')
  end

  it 'closes a star emphasis before a letter' do
    expect(described_class.plain('*mars*moon')).to eq('marsmoon')
  end

  it 'reads a line of many stars and underscores fast' do
    text = '*_' * 20_000
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    described_class.plain(text)
    expect(Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).to be < 5
  end

  it 'reads a line of many stars fast' do
    text = '*a ' * 10_000
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    described_class.plain(text)
    expect(Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).to be < 5
  end

  it 'keeps a bracket that opens no link after accents' do
    expect(described_class.plain('é [mars moon')).to eq('é [mars moon')
  end

  it 'gives the words of a link label with brackets' do
    expect(described_class.plain('[a [b] c](d) e')).to eq('a [b] c e')
  end

  it 'keeps a strong run with no spaces as its marks' do
    expect(described_class.plain('__a__b')).to eq('__a__b')
  end

  it 'turns a backslash line break into a space' do
    expect(described_class.plain("z\\\nw")).to eq('z w')
  end

  it 'reads a line of many plain words fast' do
    text = 'mars moon sol ' * 200_000
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    described_class.plain(text)
    expect(Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).to be < 1
  end
end
