RSpec.describe Eli::Md::Document do
  def size(text)
    described_class.new(text).size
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

  describe '#links' do
    def links(text)
      described_class.new(text, '.').links.map do |link|
        [link.line, link.region, link.target]
      end
    end

    it 'keeps the line, region and target of each link' do
      text = "x\n# Mars\n- [a](b.md)\n"
      expect(links(text)).to eq([[3, 'Mars', 'b.md']])
    end

    context 'with front matter' do
      let(:text) { "---\nname: x\ndescription: y\n---\n[a](pluto.md)\n" }

      it 'counts the front matter rows in the line' do
        expect(links(text)).to eq([[5, nil, 'pluto.md']])
      end
    end

    it 'gives the links before the first heading no region' do
      expect(links("[a](b.md)\n")).to eq([[1, nil, 'b.md']])
    end

    it 'gives each link of a line' do
      expect(links("[a](b.md) [c](d.md)\n").map(&:first)).to eq([1, 1])
    end

    it 'skips the links in fenced code and front matter' do
      text = "---\n[a](x.md)\n---\n```\n[b](y.md)\n```\n[c](z.md)\n"
      expect(links(text)).to eq([[7, nil, 'z.md']])
    end

    it 'keeps the target of a reference definition' do
      expect(links("[x]: b.md\n")).to eq([[1, nil, 'b.md']])
    end

    it 'skips a link inside a code span' do
      expect(links("`[a](b.md)` [c](d.md)\n")).to eq([[1, nil, 'd.md']])
    end

    it 'skips a link inside a code span of two backticks' do
      expect(links("``[a](b.md)`` [c](d.md)\n")).to eq([[1, nil, 'd.md']])
    end

    it 'keeps a link after a backtick with no closing one' do
      expect(links("` [a](b.md)\n")).to eq([[1, nil, 'b.md']])
    end

    it 'keeps a target in angle brackets with a space' do
      expect(links("[a](<my file.md>)\n")).to eq([[1, nil, 'my file.md']])
    end

    it 'keeps a reference target in angle brackets with a space' do
      expect(links("[ref]: <my file.md>\n")).to eq([[1, nil, 'my file.md']])
    end

    it 'keeps a target with balanced parentheses' do
      expect(links("[a](paren(1).md)\n")).to eq([[1, nil, 'paren(1).md']])
    end

    it 'skips an image inside a link and keeps the link' do
      expect(links("[![alt](badge.png)](moon.md)\n"))
        .to eq([[1, nil, 'moon.md']])
    end

    it 'gives no link to a target with a space and no angle brackets' do
      expect(links("[a](my file.md)\n")).to eq([])
    end

    it 'keeps the target before a title in double quotes' do
      expect(links("[a](moon.md \"Title\")\n")).to eq([[1, nil, 'moon.md']])
    end

    it 'keeps the target before a title in single quotes' do
      expect(links("[a](moon.md 'Title')\n")).to eq([[1, nil, 'moon.md']])
    end

    it 'keeps a link whose text has brackets' do
      expect(links("[a [b] c](moon.md)\n")).to eq([[1, nil, 'moon.md']])
    end
  end

  describe '#regions' do
    def regions(text)
      described_class.new(text).regions
    end

    def texts(text)
      regions(text).map { |region| region.bullets.map(&:text) }
    end

    it 'starts a region at each heading of any level' do
      expect(regions("# Mars\n- a\n## Moon\n- b\n").map(&:name))
        .to eq(%w[Mars Moon])
    end

    it 'gives each region its own bullets' do
      expect(texts("# Mars\n- a\n# Moon\n- b\n")).to eq([['a'], ['b']])
    end

    it 'keeps the line of each heading' do
      expect(regions("x\n# Mars\n- a\n## Moon\n").map(&:line)).to eq([2, 4])
    end

    it 'gives the bullets before the first heading no name' do
      expect(regions("- a\n# Mars\n").map(&:name)).to eq([nil, 'Mars'])
    end

    it 'joins the continuation lines of a bullet with one space' do
      expect(texts("# Mars\n- a\n  b\n  c\n")).to eq([['a b c']])
    end

    it 'ends a bullet at a blank line' do
      expect(texts("# Mars\n- a\n\nb\n")).to eq([['a']])
    end

    it 'keeps the mark of each bullet' do
      marks = regions("# Mars\n- a\n* b\n+ c\n").first.bullets.map(&:mark)
      expect(marks).to eq(%w[- * +])
    end

    it 'keeps the line of each bullet' do
      expect(regions("# Mars\n\n- a\n").first.bullets.map(&:line)).to eq([3])
    end

    it 'keeps the depth of an indented bullet' do
      depths = regions("# Mars\n- a\n  - b\n").first.bullets.map(&:depth)
      expect(depths).to eq([0, 2])
    end

    it 'skips the front matter' do
      text = "---\n# Hidden\n- x\n---\n# Mars\n- a\n"
      expect(regions(text).map(&:name)).to eq(%w[Mars])
    end

    it 'skips fenced code with ``` and ~~~' do
      text = "# Mars\n```\n# x\n- a\n```\n~~~\n* b\n~~~\n- c\n"
      expect(texts(text)).to eq([['c']])
    end

    it 'closes a fence only with the same mark, at least as long' do
      text = "# Sol\n````\n```\n- a\n```\n````\n- b\n"
      bullets = regions(text).first.bullets
      expect([bullets.map(&:text), bullets.map(&:line)]).to eq([['b'], [7]])
    end

    it 'ends a bullet at a horizontal rule and is no bullet' do
      ['* * *', '- - -', '---', '***', '___'].each do |rule|
        expect(texts("# Mars\n- a\n#{rule}\nb\n")).to eq([['a']])
      end
    end

    it 'ends a bullet at a table row' do
      expect(texts("# Sol\n- a\n| x | y |\n- b\n")).to eq([%w[a b]])
    end

    it 'ends a bullet at item 1' do
      ['1. x', '1) y'].each do |item|
        expect(texts("# Sol\n- a\n#{item}\n- b\n")).to eq([%w[a b]])
      end
    end

    it 'keeps a numbered item after 1 as text of the bullet' do
      expect(texts("# Sol\n- a\n2026. text\n")).to eq([['a 2026. text']])
    end

    it 'drops the closing hashes of a heading' do
      expect(regions("# Mars #\n").map(&:name)).to eq(%w[Mars])
    end

    it 'keeps a hash that touches the heading name' do
      expect(regions("# C#\n").map(&:name)).to eq(%w[C#])
    end

    it 'gives no region to a line of only hashes' do
      expect(regions("#\n- a\n").map(&:name)).to eq([nil])
    end

    it 'gives no region to a line of hashes and spaces' do
      expect(regions("# Mars\n##  \n- a\n").map(&:name)).to eq(%w[Mars])
    end

    it 'ends a bullet at a line of only hashes' do
      expect(texts("# Mars\n- a\n##\n  b\n")).to eq([['a']])
    end

    it 'keeps the code spans of a bullet as its text' do
      expect(texts("# Mars\n- `[a](b.md)` c\n")).to eq([['`[a](b.md)` c']])
    end
  end
end
