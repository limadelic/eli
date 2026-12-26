RSpec.describe Eli::Local::Rows do
  def rows(text)
    described_class.new(text).to_a.map { |row| [row.line, row.text] }
  end

  def item(text)
    described_class.new(text).to_a.last
  end

  it 'counts a star that is no emphasis' do
    expect(item('- call foo(*args, **kwargs) now').size).to eq(29)
  end

  it 'counts the stars of a glob that are no emphasis' do
    expect(item('- run rm src/*.rb and src/**/*.js').size).to eq(29)
  end

  it 'gives headings and top-level items in line order' do
    expect(rows("# mars\n\n- moon\n- sol\n"))
      .to eq([[1, '# mars'], [3, '- moon'], [4, '- sol']])
  end

  it 'gives the last heading before a list as owner' do
    expect(rows("# a\n- x\n## b\n- y\n").map(&:last))
      .to eq(['# a', '- x', '## b', '- y'])
  end

  it 'gives no row for a nested item' do
    expect(rows("- mars\n  - moon\n")).to eq([[1, '- mars']])
  end

  it 'gives no row inside a fence' do
    expect(rows("```\n- moon\n```\n- sol\n")).to eq([[4, '- sol']])
  end

  it 'gives no row inside an indented code block' do
    expect(rows("    - moon\n\n- sol\n")).to eq([[3, '- sol']])
  end

  it 'gives no row inside a blockquote' do
    expect(rows("> - moon\n- sol\n")).to eq([[2, '- sol']])
  end

  it 'gives no row inside an html comment' do
    expect(rows("<!--\n- moon\n-->\n- sol\n")).to eq([[4, '- sol']])
  end

  it 'gives no row inside a details block after a paragraph' do
    expect(rows("mars\n<details>\n- moon\n\n- sol\n")).to eq([[5, '- sol']])
  end

  it 'gives a setext heading as a row' do
    expect(rows("mars\n====\n")).to eq([[1, '# mars']])
  end

  it 'gives the closed atx heading without its marks' do
    expect(described_class.new("## mars ##\n").to_a.first.text).to eq('## mars')
  end

  it 'leaves the words of a nested item out of its size' do
    expect(item("- mars\n  - moon sol\n").size).to eq(4)
  end

  it 'gives the mark of an ordered item' do
    expect(item("1) mars\n").mark).to eq('1)')
  end

  it 'reads a crlf text as lf' do
    expect(rows("# mars\r\n- moon\r\n")).to eq([[1, '# mars'], [2, '- moon']])
  end

  it 'reads a bom as nothing' do
    expect(rows("\uFEFF# mars\n")).to eq([[1, '# mars']])
  end

  it 'reads a dash tab item as a dash space item' do
    expect(item("-\tmars\n").text).to eq('- mars')
  end

  it 'counts a tab between the words of a row as a space' do
    expect(item("- mars:\tmoon\n").size).to eq(10)
  end

  it 'keeps a tab between the words of a row in its text' do
    expect(item("- mars:\tmoon\n").text).to eq("- mars:\tmoon")
  end

  it 'reads a line separator as a space' do
    expect(item("- mars\u2028moon\n").size).to eq(9)
  end

  it 'counts an entity as its character' do
    expect(item("- mars &amp; moon\n").size).to eq(11)
  end

  it 'leaves a tab nested item out of its size' do
    expect(item("- mars\n\t- moon\n").size).to eq(4)
  end

  it 'gives no fence for a backtick in its info' do
    expect(rows("```a`b\n- moon\n")).to eq([[2, '- moon']])
  end

  it 'gives the rows after a fence in a list item' do
    expect(rows("## Rules\n- item\n\n  ```\n- one\n  ```\n- five\n"))
      .to eq([[1, '## Rules'], [2, '- item'], [5, '- one'], [7, '- five']])
  end

  it 'gives a row with one space of indent' do
    expect(rows("## Rules\n- moon: main lane\n - moon: again\n"))
      .to eq(
        [[1, '## Rules'], [2, '- moon: main lane'], [3, '- moon: again']]
      )
  end

  it 'gives a sibling item its own row' do
    expect(rows("1. mars\n2. moon\n")).to eq([[1, '1. mars'], [2, '2. moon']])
  end

  it 'counts a link inside a link label as its words' do
    expect(item('- [a [b] c](d) e').size).to eq(9)
  end

  it 'counts a strong run with no spaces as its words' do
    expect(item('- __a__b').size).to eq(6)
  end

  it 'parses the lines one time for both lists' do
    text = "# mars\n- moon\n"
    lines = Eli::Local::Reader::Text.lines(text)
    allow(Eli::Local::Reader::Blocks).to receive(:new).and_call_original
    described_class.new(text).both
    expect(Eli::Local::Reader::Blocks)
      .to have_received(:new).with(lines).once
  end
end
