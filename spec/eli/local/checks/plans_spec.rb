require 'tmpdir'

RSpec.describe Eli::Local::Checks::Plans do
  def hits(text, file = 'CLAUDE.local.moon.md')
    Eli::Local::Scan.new(text, file:).hits.map(&:text)
  end

  it 'keeps the slash of a path that names a folder' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/moon')
        File.write('plans/moon/ok.md', '')

        expect(hits("## Riley\n## Plans\n- d: plans/moon/\n"))
          .to eq(['d has no file plans/moon/'])
      end
    end
  end

  it 'keeps the slash of a path to a file' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/moon')
        File.write('plans/moon/ok.md', '')

        expect(hits("## Riley\n## Plans\n- a: plans/moon/ok.md/\n"))
          .to eq(['a has no file plans/moon/ok.md/'])
      end
    end
  end

  it 'flags a plan path that climbs out of the plans folder' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/sol')
        File.write('plans/sol/cut.md', '')

        text = "## Riley\n## Plans\n- cut: plans/moon/../sol/cut.md\n"
        expect(hits(text)).to eq(['cut is not in plans/moon/'])
      end
    end
  end

  it 'flags a plan path the file system cannot stat' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        name = "#{'a' * 300}.md"

        text = "## Riley\n## Plans\n- d: plans/moon/#{name}\n"
        expect(hits(text)).to eq(["d has no file plans/moon/#{name}"])
      end
    end
  end

  it 'gives a fault for a plan path with a null byte' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/moon')

        text = "## Riley\n## Plans\n- d: plans/moon/a\0b.md\n"
        expect(hits(text)).to eq(["d has no file plans/moon/a\0b.md"])
      end
    end
  end

  it 'keeps the plans folder of a dotted fork name' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/a.b')
        File.write('plans/a.b/cut.md', '')

        text = "## Riley\n## Plans\n- cut: plans/a.b/cut.md\n"
        expect(hits(text, 'CLAUDE.local.a.b.md')).to eq([])
      end
    end
  end

  it 'leaves a mark with a plan file' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/moon')
        File.write('plans/moon/cut.md', '')

        text = "## Riley\n- \"Cut [cut].\"\n## Plans\n- cut: plans/moon/cut.md"
        expect(hits("#{text}\n")).to eq([])
      end
    end
  end

  it 'leaves a checkbox in the todo' do
    expect(hits("## Riley\n## Todo\n- [x] ship: it\n")).to eq([])
  end

  it 'leaves a link in the todo' do
    text = "## Riley\n## Todo\n- read: [cut](https://x.y/cut)\n"
    expect(hits(text)).to eq([])
  end
end
