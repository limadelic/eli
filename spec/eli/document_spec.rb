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

  describe '#regions' do
    def regions(text)
      described_class.new(text, 'f').regions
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
  end
end
