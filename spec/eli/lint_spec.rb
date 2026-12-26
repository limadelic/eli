require 'fileutils'
require 'tmpdir'

RSpec.describe Eli::Lint do
  let(:home) { Dir.mktmpdir }
  let(:dir) { Dir.mktmpdir }
  let(:file) { File.join(home, '.claude', 'CLAUDE.md') }

  after do
    FileUtils.remove_entry(home)
    FileUtils.remove_entry(dir)
  end

  def write(text)
    FileUtils.mkdir_p(File.dirname(file))
    File.write(file, text)
  end

  def template(text)
    File.write(File.join(dir, 'moon.yml'), text)
    stub_const('Eli::Template::DIR', dir)
  end

  it 'gives no lines when the global CLAUDE.md is clean' do
    write("# Core rules\n")

    expect(described_class.new('global', home).lines).to eq([])
  end

  it 'gives no lines when the global CLAUDE.md is 200 lines' do
    write("# Core rules\n" + "x\n" * 199)

    expect(described_class.new('global', home).lines).to eq([])
  end

  it 'gives the lines fault when the global CLAUDE.md is over 200 lines' do
    write("# Core rules\n" + "x\n" * 200)

    expect(described_class.new('global', home).lines)
      .to eq(['~/.claude/CLAUDE.md:201 lines 201 > 200'])
  end

  it 'raises when the global CLAUDE.md cannot be read' do
    write("# Core rules\n")
    File.chmod(0, file)

    expect { described_class.new('global', home).lines }
      .to raise_error(Eli::Error, '~/.claude/CLAUDE.md cannot be read')
  ensure
    File.chmod(0o644, file)
  end

  it 'raises when the global CLAUDE.md is UTF-16' do
    write("\uFEFF# Core rules\n".encode('UTF-16LE'))

    expect { described_class.new('global', home).lines }
      .to raise_error(Eli::Error, '~/.claude/CLAUDE.md is not UTF-8')
  end

  it 'checks a file with bytes that are not UTF-8' do
    write("# Core rules\n" + "x\xFF\n" * 200)

    expect(described_class.new('global', home).lines)
      .to eq(['~/.claude/CLAUDE.md:201 lines 201 > 200'])
  end

  it 'raises when there is no global CLAUDE.md' do
    expect { described_class.new('global', home).lines }
      .to raise_error(Eli::Error, 'no ~/.claude/CLAUDE.md')
  end

  it 'runs a second template with no new ruby' do
    template("file: ~/moon.md\nlines: 2\n")
    File.write(File.join(home, 'moon.md'), "a\nb\nc\n")

    expect(described_class.new('moon', home).lines)
      .to eq(['~/moon.md:3 lines 3 > 2'])
  end

  it 'sorts the faults of all checks by line' do
    template("file: ~/moon.md\nlines: 2\nbullets:\n  mark: \"-\"\n")
    File.write(File.join(home, 'moon.md'), "# Moon\n* a\nb\nc\n")

    expect(described_class.new('moon', home).lines)
      .to eq(['~/moon.md:2 Moon mark * is not -', '~/moon.md:3 lines 4 > 2'])
  end

  it 'checks each region with its own limits and the regions of the template' do
    template(<<~YAML)
      file: ~/moon.md
      bullets:
        mark: "-"
        max: 7
      regions:
        Mars:
          required: true
        Moon:
          bullets:
            max: 20
        Sol:
    YAML
    rows = ['# Pluto', '- a', '# Moon', *Array.new(10, '- b'), '# Sol']
    rows += [*Array.new(7, '- c'), '* d']
    File.write(File.join(home, 'moon.md'), rows.join("\n") + "\n")

    expect(described_class.new('moon', home).lines)
      .to eq(
        [
          '~/moon.md:1 Pluto is not a region',
          '~/moon.md:1 Mars is missing',
          '~/moon.md:22 Sol mark * is not -',
          '~/moon.md:22 Sol bullets 8 > 7'
        ]
      )
  end

  it 'raises for a key that eli does not know, before the file check' do
    template("file: ~/moon.md\nbogus: 1\n")

    expect { described_class.new('moon', home).lines }
      .to raise_error(Eli::Error, 'moon.yml bogus: unknown key')
  end

  it 'checks the bullets of a region when the template has no bullets' do
    template(<<~YAML)
      file: ~/moon.md
      regions:
        Moon:
          bullets:
            max: 2
    YAML
    File.write(File.join(home, 'moon.md'), "# Moon\n- a\n- b\n- c\n")

    expect(described_class.new('moon', home).lines)
      .to eq(['~/moon.md:4 Moon bullets 3 > 2'])
  end

  it 'reads the global section of the .eli.yml next to the file' do
    write("# Sol\n- a\n- b\n")
    FileUtils.mkdir_p(File.dirname(file))
    File.write(
      File.join(File.dirname(file), '.eli.yml'),
      "global:\n  bullets:\n    max: 1\n"
    )

    expect(described_class.new('global', home).lines)
      .to eq(['~/.claude/CLAUDE.md:3 Sol bullets 2 > 1'])
  end

  it 'reads the global .eli.yml whatever the cwd is' do
    write("# Sol\n- a\n- b\n- c\n")
    File.write(
      File.join(File.dirname(file), '.eli.yml'),
      "global:\n  bullets:\n    max: 2\n"
    )

    Dir.chdir(dir) do
      expect(described_class.new('global', home).lines)
        .to eq(['~/.claude/CLAUDE.md:4 Sol bullets 3 > 2'])
    end
  end

  it 'gives no lines for a file with only Shortcuts and one bullet' do
    write("# Shortcuts\n- a\n")

    expect(described_class.new('global', home).lines).to eq([])
  end

  it 'gives no lines for any heading when there is no global key' do
    write("# Mars\n# Sol\n")

    expect(described_class.new('global', home).lines).to eq([])
  end

  it 'ignores the branches of the global .eli.yml' do
    write("# Sol\n- a\n")
    File.write(
      File.join(File.dirname(file), '.eli.yml'),
      "branches: [mars]\nglobal:\n  bullets:\n    max: 2\n"
    )

    expect(described_class.new('global', home).lines).to eq([])
  end

  def yml(text)
    File.write(File.join(File.dirname(file), '.eli.yml'), text)
  end

  it 'names a global .eli.yml that does not parse by its home path' do
    write("# Core rules\n")
    yml("global: [\n")

    expect { described_class.new('global', home, dir).lines }
      .to raise_error(Eli::Error, '~/.claude/.eli.yml does not parse')
  end

  it 'names a global .eli.yml that cannot be read by its home path' do
    write("# Core rules\n")
    yml("global:\n  lines: 1\n")
    File.chmod(0, File.join(File.dirname(file), '.eli.yml'))

    expect { described_class.new('global', home, dir).lines }
      .to raise_error(Eli::Error, '~/.claude/.eli.yml cannot be read')
  end

  it 'names a global .eli.yml as .eli.yml when eli runs in ~/.claude' do
    write("# Core rules\n")
    yml("global: [\n")

    expect { described_class.new('global', home, File.dirname(file)).lines }
      .to raise_error(Eli::Error, '.eli.yml does not parse')
  end

  it 'names a global bad value by its home path, the template way' do
    write("# Core rules\n")
    yml("global:\n  bullets:\n    maxx: 1\n")

    expect { described_class.new('global', home, dir).lines }
      .to raise_error(
        Eli::Error, '~/.claude/.eli.yml global.bullets.maxx: unknown key'
      )
  end

  describe 'the shipped Shortcuts limit' do
    def bullets(heading, count)
      write("# #{heading}\n" + "- a\n" * count)
      described_class.new('global', home).lines
    end

    it 'gives no lines for Shortcuts with 20 bullets' do
      expect(bullets('Shortcuts', 20)).to eq([])
    end

    it 'gives the bullets fault for Shortcuts with 21 bullets' do
      expect(bullets('Shortcuts', 21))
        .to eq(['~/.claude/CLAUDE.md:22 Shortcuts bullets 21 > 20'])
    end

    it 'keeps 7 bullets for any other section' do
      expect(bullets('Sol', 8))
        .to eq(['~/.claude/CLAUDE.md:9 Sol bullets 8 > 7'])
    end

    it 'gives no lines for a section Mars with no Core rules' do
      write("# Mars\n- a\n")

      expect(described_class.new('global', home).lines).to eq([])
    end

    it 'keeps 7 bullets for Shortcuts when the user sets a global key' do
      write('')
      yml("global:\n  bullets:\n    max: 9\n")

      expect(bullets('Shortcuts', 10))
        .to eq(['~/.claude/CLAUDE.md:11 Shortcuts bullets 10 > 9'])
    end

    it 'gives a fault for Shortcuts when user regions have no Shortcuts' do
      write("# Mars\n# Shortcuts\n")
      yml("global:\n  regions:\n    Mars:\n")

      expect(described_class.new('global', home, dir).lines)
        .to eq(['~/.claude/CLAUDE.md:2 Shortcuts is not a region'])
    end

    it 'refuses a user open key as an unknown key' do
      write('')
      yml("global:\n  open: true\n")

      expect { described_class.new('global', home, dir).lines }
        .to raise_error(
          Eli::Error, '~/.claude/.eli.yml global.open: unknown key'
        )
    end

    it 'gives no fault for an unlisted heading in an open template' do
      template("file: ~/moon.md\nopen: true\nregions:\n  Mars:\n")
      File.write(File.join(home, 'moon.md'), "# Pluto\n")

      expect(described_class.new('moon', home).lines).to eq([])
    end
  end
end
