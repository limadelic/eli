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

  it 'flags a relative plan path that leaves the folder to a file' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/moon')
        File.write('x.md', '')

        text = "## Riley\n## Plans\n- cut: plans/moon/../../x.md\n"
        expect(hits(text)).to eq(['cut is not in plans/moon/'])
      end
    end
  end

  it 'flags a full plan path that leaves the folder to a file' do
    Dir.mktmpdir do |dir|
      Dir.mkdir("#{dir}/plans")
      Dir.mkdir("#{dir}/plans/moon")
      File.write("#{dir}/x.md", '')

      text = "## Riley\n## Plans\n- cut: #{dir}/plans/moon/../../x.md\n"
      expect(hits(text, "#{dir}/CLAUDE.local.moon.md"))
        .to eq(['cut is not in plans/moon/'])
    end
  end

  it 'flags a ~/ plan path that leaves the folder to a file' do
    Dir.mktmpdir do |home|
      Dir.mkdir("#{home}/mars")
      Dir.mkdir("#{home}/mars/plans")
      Dir.mkdir("#{home}/mars/plans/moon")
      File.write("#{home}/mars/x.md", '')

      with_home(home) do
        text = "## Riley\n## Plans\n- cut: ~/mars/plans/moon/../../x.md\n"
        expect(hits(text, "#{home}/mars/CLAUDE.local.moon.md"))
          .to eq(['cut is not in plans/moon/'])
      end
    end
  end

  it 'leaves a plan path with a .. that stays in the folder' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/moon')
        File.write('plans/moon/cut.md', '')

        text = "## Riley\n## Plans\n- cut: plans/moon/a/../cut.md\n"
        expect(hits(text)).to eq([])
      end
    end
  end

  it 'flags a plan path the file system cannot stat' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        name = "#{'a' * 300}.md"

        text = "## Riley\n## Plans\n- d: plans/moon/#{name}\n"
        expect(hits(text))
          .to eq(
            ['over 200 characters, cut 117', "d has no file plans/moon/#{name}"]
          )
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

  it 'reads a plan beside the local from another folder' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('mars')
        Dir.mkdir('mars/plans')
        Dir.mkdir('mars/plans/moon')
        File.write('mars/plans/moon/cut.md', '')

        text = "## Riley\n## Plans\n- cut: plans/moon/cut.md\n"
        expect(hits(text, 'mars/CLAUDE.local.moon.md')).to eq([])
      end
    end
  end

  it 'flags a plan that is missing beside the local' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('mars')

        text = "## Riley\n## Plans\n- cut: plans/moon/cut.md\n"
        expect(hits(text, 'mars/CLAUDE.local.moon.md'))
          .to eq(['cut has no file plans/moon/cut.md'])
      end
    end
  end

  it 'reads a home plan in the home plans folder' do
    Dir.mktmpdir do |home|
      Dir.mkdir("#{home}/.claude")
      Dir.mkdir("#{home}/.claude/plans")
      File.write("#{home}/.claude/plans/cut.md", '')
      Dir.mkdir("#{home}/mars")

      with_home(home) do
        text = "## Riley\n## Plans\n- cut: ~/.claude/plans/cut.md\n"
        expect(hits(text, "#{home}/mars/CLAUDE.local.moon.md")).to eq([])
      end
    end
  end

  it 'flags a home plan with no file' do
    Dir.mktmpdir do |home|
      Dir.mkdir("#{home}/.claude")
      Dir.mkdir("#{home}/.claude/plans")
      Dir.mkdir("#{home}/mars")

      with_home(home) do
        text = "## Riley\n## Plans\n- cut: ~/.claude/plans/gone.md\n"
        expect(hits(text, "#{home}/mars/CLAUDE.local.moon.md"))
          .to eq(['cut has no file ~/.claude/plans/gone.md'])
      end
    end
  end

  it 'flags a plan in another folder of the home' do
    Dir.mktmpdir do |home|
      Dir.mkdir("#{home}/other")
      File.write("#{home}/other/cut.md", '')
      Dir.mkdir("#{home}/mars")

      with_home(home) do
        text = "## Riley\n## Plans\n- cut: ~/other/cut.md\n"
        expect(hits(text, "#{home}/mars/CLAUDE.local.moon.md"))
          .to eq(['cut is not in plans/moon/'])
      end
    end
  end

  it 'flags a home plan path that climbs out of the home plans folder' do
    Dir.mktmpdir do |home|
      Dir.mkdir("#{home}/.claude")
      Dir.mkdir("#{home}/.claude/plans")
      File.write("#{home}/x.md", '')
      Dir.mkdir("#{home}/mars")

      with_home(home) do
        text = "## Riley\n## Plans\n- cut: ~/.claude/plans/../x.md\n"
        expect(hits(text, "#{home}/mars/CLAUDE.local.moon.md"))
          .to eq(['cut is not in plans/moon/'])
      end
    end
  end

  it 'flags a plan that is only in the folder where the person stands' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/moon')
        File.write('plans/moon/cut.md', '')
        Dir.mkdir('mars')

        text = "## Riley\n## Plans\n- cut: plans/moon/cut.md\n"
        expect(hits(text, 'mars/CLAUDE.local.moon.md'))
          .to eq(['cut has no file plans/moon/cut.md'])
      end
    end
  end

  it 'reads a ~/ plan path from the home' do
    Dir.mktmpdir do |home|
      Dir.mkdir("#{home}/mars")
      Dir.mkdir("#{home}/mars/plans")
      Dir.mkdir("#{home}/mars/plans/moon")
      File.write("#{home}/mars/plans/moon/cut.md", '')

      with_home(home) do
        text = "## Riley\n## Plans\n- cut: ~/mars/plans/moon/cut.md\n"
        expect(hits(text, "#{home}/mars/CLAUDE.local.moon.md")).to eq([])
      end
    end
  end

  it 'reads a full plan path as it is' do
    Dir.mktmpdir do |dir|
      Dir.mkdir("#{dir}/mars")
      Dir.mkdir("#{dir}/mars/plans")
      Dir.mkdir("#{dir}/mars/plans/moon")
      File.write("#{dir}/mars/plans/moon/cut.md", '')

      text = "## Riley\n## Plans\n- cut: #{dir}/mars/plans/moon/cut.md\n"
      expect(hits(text, "#{dir}/mars/CLAUDE.local.moon.md")).to eq([])
    end
  end

  it 'reads the path after the comma of a plan row' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/moon')
        File.write('plans/moon/cut.md', '')

        text = "## Riley\n## Plans\n- cut: what it is, plans/moon/cut.md\n"
        expect(hits(text)).to eq([])
      end
    end
  end

  it 'reads the path after the last comma of a plan row' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/moon')
        File.write('plans/moon/cut.md', '')

        text = "## Riley\n## Plans\n- cut: a, b, plans/moon/cut.md\n"
        expect(hits(text)).to eq([])
      end
    end
  end

  it 'reads a plan row with no comma as before' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/moon')
        File.write('plans/moon/cut.md', '')

        text = "## Riley\n## Plans\n- cut: plans/moon/cut.md\n"
        expect(hits(text)).to eq([])
      end
    end
  end

  it 'names the path after the comma when that file is missing' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/moon')

        text = "## Riley\n## Plans\n- cut: what it is, plans/moon/gone.md\n"
        expect(hits(text))
          .to eq(['cut has no file plans/moon/gone.md'])
      end
    end
  end

  it 'reads a path with a space after the comma' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/moon')
        File.write('plans/moon/my cut.md', '')

        text = "## Riley\n## Plans\n- cut: what it is, plans/moon/my cut.md\n"
        expect(hits(text)).to eq([])
      end
    end
  end

  def with_home(home)
    was = ENV.fetch('HOME', nil)
    ENV['HOME'] = home
    yield
  ensure
    ENV['HOME'] = was
  end
end
