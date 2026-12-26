require 'stringio'
require 'tmpdir'

RSpec.describe Eli::Local::Run do
  def run(argv, dir)
    out = StringIO.new
    err = StringIO.new
    code = Dir.chdir(dir) { described_class.new(argv, out:, err:).code }
    [code, out.string, err.string]
  end

  it 'prints the hits of a named file and returns 1' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'notes.md'), "## Rules\n- mars moon\n")

      expect(run(['notes.md'], dir))
        .to eq([1, "notes.md:2 local/keyed must be \"- <key>: <words>\"\n", ''])
    end
  end

  it 'prints a bullet hit on stdout and returns 1' do
    Dir.mktmpdir do |dir|
      File.write(
        File.join(dir, 'CLAUDE.local.md'), "## Rules\n\n* moon: main lane\n"
      )

      expect(run(['CLAUDE.local.md'], dir))
        .to eq([1, "CLAUDE.local.md:3 bullet * must be -\n", ''])
    end
  end

  it 'reports an unreadable file on stderr and returns 2' do
    Dir.mktmpdir do |dir|
      File.write(
        File.join(dir, 'CLAUDE.local.md'), "## Rules\n\n- moon: main lane\n"
      )
      File.chmod(0o000, File.join(dir, 'CLAUDE.local.md'))

      expect(run(['CLAUDE.local.md'], dir))
        .to eq([2, '', "CLAUDE.local.md cannot be read\n"])
    end
  end

  it 'reports a UTF-16 file as not UTF-8 on stderr and returns 2' do
    Dir.mktmpdir do |dir|
      File.binwrite(
        File.join(dir, 'CLAUDE.local.md'),
        "\uFEFF## Rules\n\n- moon: main lane\n".encode('UTF-16LE')
      )

      expect(run(['CLAUDE.local.md'], dir))
        .to eq([2, '', "CLAUDE.local.md is not UTF-8\n"])
    end
  end

  it 'says the file is clean and returns 0 with no file given' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.local.md'), "## Rules\n- mars: moon\n")
      real = File.realpath(dir)

      expect(run([], dir)).to eq([0, "#{real}/CLAUDE.local.md is clean\n", ''])
    end
  end

  it 'checks the role of the local with no file given' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.local.md'), "## Rules\n- mars: moon\n")
      real = File.realpath(dir)

      expect(run(['role'], dir))
        .to eq(
          [
            1,
            "#{real}/CLAUDE.local.md:1 local/role needs a role line, " \
            "add \"- role: <words>\" to \"## Rules\"\n",
            ''
          ]
        )
    end
  end

  it 'says the role line is there with no file given' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.local.md'), "## Rules\n- role: core\n")
      real = File.realpath(dir)

      expect(run(['role'], dir))
        .to eq([0, "#{real}/CLAUDE.local.md is clean\n", ''])
    end
  end

  it 'checks the gig of the local with no file given' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.local.md'), "## Rules\n- mars: moon\n")
      real = File.realpath(dir)

      expect(run(['gig'], dir))
        .to eq(
          [
            1,
            "#{real}/CLAUDE.local.md:1 local/gig needs a gig line, " \
            "add \"- gig: <words>\" to \"## Rules\"\n",
            ''
          ]
        )
    end
  end

  it 'says the gig line is there with no file given' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.local.md'), "## Rules\n- gig: solo\n")
      real = File.realpath(dir)

      expect(run(['gig'], dir))
        .to eq([0, "#{real}/CLAUDE.local.md is clean\n", ''])
    end
  end

  it 'reports a missing local for role and gig with no file given' do
    Dir.mktmpdir do |dir|
      real = File.realpath(dir)

      %w[role gig].each do |mode|
        expect(run([mode], dir))
          .to eq([2, '', "no file #{real}/CLAUDE.local.md\n"])
      end
    end
  end

  it 'says a role line needs the role run in a gig run of a file' do
    Dir.mktmpdir do |dir|
      File.write(
        File.join(dir, 'CLAUDE.local.md'),
        "## Rules\n- role: core\n- gig: solo\n"
      )

      expect(run(%w[gig CLAUDE.local.md], dir))
        .to eq(
          [
            1,
            "CLAUDE.local.md:2 local/role a role line needs eli local role\n",
            ''
          ]
        )
    end
  end

  it 'says a role line needs the role run in a plain run' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.local.md'), "## Rules\n- role: core\n")

      expect(run(['CLAUDE.local.md'], dir))
        .to eq(
          [
            1,
            "CLAUDE.local.md:2 local/role a role line needs eli local role\n",
            ''
          ]
        )
    end
  end

  it 'leaves a folder with the name of a local out' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'CLAUDE.local.md'))
      File.write(
        File.join(dir, 'CLAUDE.local.md', 'notes.md'), "- moon: main lane\n"
      )
      real = File.realpath(dir)

      expect(run([], dir))
        .to eq([2, '', "no file #{real}/CLAUDE.local.md\n"])
    end
  end

  it 'reports a missing file on stderr and returns 2' do
    Dir.mktmpdir do |dir|
      expect(run(['nope.md'], dir)).to eq([2, '', "no file nope.md\n"])
    end
  end

  it 'reports a missing file beside a finding and returns 2' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.local.md'), "## Rules\n- mars moon\n")

      expect(run(%w[nope.md CLAUDE.local.md], dir))
        .to eq(
          [
            2,
            "CLAUDE.local.md:2 local/keyed must be \"- <key>: <words>\"\n",
            "no file nope.md\n"
          ]
        )
    end
  end

  it 'says no file for a folder with no local and returns 2' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))

      expect(run(['moon'], dir))
        .to eq([2, '', "no file moon/CLAUDE.local.md\n"])
    end
  end

  it 'says no file for a folder with only a clean CLAUDE.md and returns 2' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      File.write(File.join(dir, 'moon', 'CLAUDE.md'), "# Moon\n")

      expect(run(['moon'], dir))
        .to eq([2, '', "no file moon/CLAUDE.local.md\n"])
    end
  end

  it 'says no file for a folder with only a clean SKILL.md and returns 2' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      File.write(
        File.join(dir, 'moon', 'SKILL.md'),
        "---\nname: moon\n---\n# Moon\n\n## Steps\n- mars: moon\n"
      )

      expect(run(['moon'], dir))
        .to eq([2, '', "no file moon/CLAUDE.local.md\n"])
    end
  end

  it 'checks only the local of a folder with other lintable files' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      Dir.mkdir(File.join(dir, 'moon', 'agents'))
      File.write(
        File.join(dir, 'moon', 'SKILL.md'),
        "---\nname: moon\n---\n# Moon\n\n## Steps\n- mars: moon\n"
      )
      File.write(File.join(dir, 'moon', 'CLAUDE.md'), "# Moon\n")
      File.write(File.join(dir, 'moon', 'agents', 'moon.md'), "# Moon\n")
      File.write(
        File.join(dir, 'moon', 'CLAUDE.local.md'), "## Rules\n- mars moon\n"
      )

      expect(run(['moon'], dir))
        .to eq(
          [
            1,
            "moon/CLAUDE.local.md:2 local/keyed must be \"- <key>: <words>\"\n",
            ''
          ]
        )
    end
  end

  it 'says no file for a folder with only a local backup and returns 2' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      File.write(
        File.join(dir, 'moon', 'CLAUDE.local.md.bak'), "## Rules\n- mars moon\n"
      )

      expect(run(['moon'], dir))
        .to eq([2, '', "no file moon/CLAUDE.local.md\n"])
    end
  end

  it 'prints the findings of a folder beside an empty one' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      Dir.mkdir(File.join(dir, 'mars'))
      File.write(
        File.join(dir, 'mars', 'CLAUDE.local.md'), "## Rules\n- mars moon\n"
      )

      expect(run(%w[moon mars], dir))
        .to eq(
          [
            2,
            "mars/CLAUDE.local.md:2 local/keyed must be \"- <key>: <words>\"\n",
            "no file moon/CLAUDE.local.md\n"
          ]
        )
    end
  end

  it 'gives one slash for a folder typed with a slash' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))

      expect(run(['moon/'], dir))
        .to eq([2, '', "no file moon/CLAUDE.local.md\n"])
    end
  end

  it 'holds a folder with only a fork local' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      File.write(
        File.join(dir, 'moon', 'CLAUDE.local.mars.md'),
        "## Riley\n- \"Get eli local done.\"\n\n## Rules\n- mars: moon\n"
      )

      expect(run(['moon'], dir)).to eq([0, '', ''])
    end
  end

  it 'reports a missing fork on stderr and returns 2' do
    Dir.mktmpdir do |dir|
      real = File.realpath(dir)

      expect(run(%w[fork mars], dir))
        .to eq([2, '', "no file #{real}/CLAUDE.local.mars.md\n"])
    end
  end

  it 'checks a fork with its name' do
    Dir.mktmpdir do |dir|
      File.write(
        File.join(dir, 'CLAUDE.local.mars.md'),
        "## Riley\n- \"Get eli local done.\"\n\n" \
        "## Rules\n- mars: the human asked\n"
      )
      real = File.realpath(dir)

      expect(run(%w[fork mars], dir)[1])
        .to eq(
          "#{real}/CLAUDE.local.mars.md:5 local/nohuman " \
          "names the human, cut the name\n"
        )
    end
  end

  it 'walks a folder for its lintable files' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'fork'))
      File.write(
        File.join(dir, 'fork', 'CLAUDE.local.md'), "## Rules\n- mars moon\n"
      )

      expect(run(['./fork'], dir)[1])
        .to eq(
          "./fork/CLAUDE.local.md:2 local/keyed must be \"- <key>: <words>\"\n"
        )
    end
  end

  it 'prints the hits of a path in a folder as it is given' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'short'))
      File.write(File.join(dir, 'short', 'SKILL.md'), "## Rules\n- no key\n")

      expect(run(['short/SKILL.md'], dir)[1])
        .to eq("short/SKILL.md:2 local/keyed must be \"- <key>: <words>\"\n")
    end
  end

  it 'prints the hits of an absolute path as absolute' do
    Dir.mktmpdir do |dir|
      file = File.join(dir, 'notes.md')
      File.write(file, "## Rules\n- mars moon\n")

      expect(run([file], dir)[1])
        .to eq("#{file}:2 local/keyed must be \"- <key>: <words>\"\n")
    end
  end

  it 'shows a null byte in a plan path as \0' do
    Dir.mktmpdir do |dir|
      File.write(
        File.join(dir, 'CLAUDE.local.mars.md'),
        "## Riley\n- \"Cut it.\"\n## Plans\n- nul: plans/mars/a\0b.md\n"
      )
      real = File.realpath(dir)

      expect(run(%w[fork mars], dir)[1])
        .to eq(
          "#{real}/CLAUDE.local.mars.md:4 " \
          "local/plans nul has no file plans/mars/a\\0b.md\n"
        )
    end
  end

  it 'sorts the hits by file, then by line' do
    Dir.mktmpdir do |dir|
      text = "## Rules\n- mars moon\n#{"\n" * 7}* moon: main lane\n"
      File.write(File.join(dir, 'mars.md'), text)
      File.write(File.join(dir, 'sol.md'), text)

      expect(run(%w[sol.md mars.md], dir)[1].lines)
        .to eq(
          [
            "mars.md:2 local/keyed must be \"- <key>: <words>\"\n",
            "mars.md:10 bullet * must be -\n",
            "sol.md:2 local/keyed must be \"- <key>: <words>\"\n",
            "sol.md:10 bullet * must be -\n"
          ]
        )
    end
  end

  def tree(dir, text)
    File.write(File.join(dir, '.eli.yml'), text)
    File.write(
      File.join(dir, 'CLAUDE.local.md'), "## Rules\n\n* moon: main lane\n"
    )
    Dir.mkdir(File.join(dir, 'sub'))
  end

  def lint(text, argv = ['CLAUDE.local.md'], sub = '')
    Dir.mktmpdir do |dir|
      tree(dir, text)
      run(argv, File.join(dir, sub))
    end
  end

  it 'raises an error for a broken .eli.yml' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "a: [\n")

      expect { run([], dir) }
        .to raise_error(Eli::Error, '.eli.yml does not parse')
    end
  end

  it 'names an invalid value in .eli.yml and lints nothing' do
    expect { lint("sections: off\n") }
      .to raise_error(Eli::Error, '.eli.yml sections: invalid value "off"')
  end

  it 'names a pattern local with no {name} and lints nothing' do
    expect { lint("patterns:\n  solo:\n    local: CLAUDE.local.md\n") }
      .to raise_error(
        Eli::Error, '.eli.yml patterns: solo.local must have {name} one time'
      )
  end

  it 'names a .eli.yml that does not parse and lints nothing' do
    expect { lint("sections: [\n") }
      .to raise_error(Eli::Error, '.eli.yml does not parse')
  end

  it 'names a .eli.yml that is a list and lints nothing' do
    expect { lint("- sol\n") }
      .to raise_error(Eli::Error, '.eli.yml is not a map')
  end

  it 'names a .eli.yml fault for solo too' do
    expect { lint("sections: off\n", %w[solo mars]) }
      .to raise_error(Eli::Error, '.eli.yml sections: invalid value "off"')
  end

  it 'names a parent .eli.yml fault with its full path outside home' do
    Dir.mktmpdir do |dir|
      tree(dir, "sections: off\n")
      file = File.join(File.realpath(dir), '.eli.yml')
      expect { run(['CLAUDE.local.md'], File.join(dir, 'sub')) }
        .to raise_error(Eli::Error, "#{file} sections: invalid value \"off\"")
    end
  end

  it 'lints a file with branches, global and patterns' do
    text = "branches: [sol]\nglobal:\n  lines: 1\n" \
           "patterns:\n  duo:\n    claude: CLAUDE.md\n"

    expect(lint(text))
      .to eq([1, "CLAUDE.local.md:3 bullet * must be -\n", ''])
  end
end
