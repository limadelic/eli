require 'fileutils'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Fork::Folder do
  include Capture

  RILEY_NOVA = "## Riley\n- \"Fixture.\"\n\n## Rules\n- nova: Fixture.\n".freeze

  def in_folder
    Dir.mktmpdir do |root|
      folder = File.join(File.realpath(root), 'moon')
      FileUtils.mkdir_p(folder)
      yield folder
    end
  end

  def write(folder, file, text = "# Fixture\n")
    File.write(File.join(folder, file), text)
  end

  def locals(folder, *rows)
    write(folder, 'CLAUDE.local.md', "## Locals\n#{rows.join}")
  end

  def row(name, path)
    "- #{name}: #{path}\n"
  end

  def says(folder, text)
    "#{folder} fork/local #{text}"
  end

  def in_home
    Dir.mktmpdir { |home| yield home }
  end

  def lines_of(folder, rows: [[:local, 'CLAUDE.local.{name}.md']], home: nil)
    described_class.new('fork', folder, rows, home || Dir.home).lines
  end

  def locked_of(folder, rows: [[:local, 'CLAUDE.local.{name}.md']])
    described_class.new('fork', folder, rows, Dir.home).locked
  end

  def without(path, mode)
    kept = File.stat(path).mode & 0o7777
    File.chmod(mode, path)
    yield
  ensure
    File.chmod(kept, path)
  end

  it 'a fork with its local is clean' do
    in_folder do |folder|
      locals(folder, row('nova', "#{folder}/CLAUDE.local.nova.md"))
      write(folder, 'CLAUDE.local.nova.md')
      expect(lines_of(folder)).to eq([])
    end
  end

  it 'a relative path in a row is reported' do
    in_folder do |folder|
      locals(folder, row('nova', 'CLAUDE.local.nova.md'))
      write(folder, 'CLAUDE.local.nova.md')
      want = "#{folder}/CLAUDE.local.nova.md"
      expect(lines_of(folder)).to eq(
        [says(folder, "nova is CLAUDE.local.nova.md, not #{want}")]
      )
    end
  end

  it 'a fork name with a null byte has no file' do
    in_folder do |folder|
      locals(folder, row("a\0b", "#{folder}/CLAUDE.local.a\0b.md"))
      expect(lines_of(folder)).to eq(
        [says(folder, "has no file CLAUDE.local.a\0b.md")]
      )
    end
  end

  it 'gives no line for a non-local row with a null byte in its name' do
    in_folder do |folder|
      rows = [[:local, 'CLAUDE.local.{name}.md'], [:claude, "CLAUDE\0.md"]]
      expect(described_class.new('fork', folder, rows, folder).lines).to eq([])
    end
  end

  it 'a fork named two times is reported once' do
    in_folder do |folder|
      line = row('nova', "#{folder}/CLAUDE.local.nova.md")
      locals(folder, line, line)
      expect(lines_of(folder)).to eq(
        [says(folder, 'has no file CLAUDE.local.nova.md')]
      )
    end
  end

  it 'a path through a linked folder is right' do
    in_folder do |folder|
      root = File.dirname(folder)
      File.symlink(folder, File.join(root, 'mond'))
      locals(folder, row('nova', "#{root}/mond/CLAUDE.local.nova.md"))
      write(folder, 'CLAUDE.local.nova.md')
      expect(lines_of(folder)).to eq([])
    end
  end

  it 'a folder with the name of a fork local is not one' do
    in_folder do |folder|
      sol = File.join(folder, 'CLAUDE.local.sol.md')
      FileUtils.mkdir(sol)
      write(sol, 'notes.md')
      expect(lines_of(folder)).to eq([])
    end
  end

  it 'a folder with no local is clean' do
    in_folder do |folder|
      write(folder, 'CLAUDE.md', "# Moon\n")
      expect(lines_of(folder)).to eq([])
    end
  end

  it 'a local with no locals section is clean' do
    in_folder do |folder|
      write(folder, 'CLAUDE.local.md', "## Rules\n- moon: Fixture.\n")
      expect(lines_of(folder)).to eq([])
    end
  end

  it 'a fork local when there is no locals section is reported' do
    in_folder do |folder|
      write(folder, 'CLAUDE.local.md', "## Rules\n- moon: Fixture.\n")
      write(folder, 'CLAUDE.local.sol.md')
      expect(lines_of(folder)).to eq(
        [says(folder, 'CLAUDE.local.sol.md has no row')]
      )
    end
  end

  it 'a fork local with no row comes before the path lines' do
    in_folder do |folder|
      locals(folder, row('nova', '/moon/nova.md'))
      write(folder, 'CLAUDE.local.nova.md')
      write(folder, 'CLAUDE.local.sol.md')
      want = "#{folder}/CLAUDE.local.nova.md"
      found = [
        says(folder, 'CLAUDE.local.sol.md has no row'),
        says(folder, "nova is /moon/nova.md, not #{want}")
      ]
      expect(lines_of(folder)).to eq(found)
    end
  end

  it 'a row with another path is reported' do
    in_folder do |folder|
      locals(folder, row('nova', '/moon/nova.md'))
      write(folder, 'CLAUDE.local.nova.md')
      want = "#{folder}/CLAUDE.local.nova.md"
      expect(lines_of(folder)).to eq(
        [says(folder, "nova is /moon/nova.md, not #{want}")]
      )
    end
  end

  it 'a fork row with no file is reported' do
    in_folder do |folder|
      locals(folder, row('nova', "#{folder}/CLAUDE.local.nova.md"))
      expect(lines_of(folder)).to eq(
        [says(folder, 'has no file CLAUDE.local.nova.md')]
      )
    end
  end

  it 'a config fork local is checked' do
    in_folder do |folder|
      locals(folder, row('nova', "#{folder}/L-nova.md"))
      rows = [[:local, 'L-{name}.md']]
      expect(lines_of(folder, rows: rows)).to eq(
        [says(folder, 'has no file L-nova.md')]
      )
    end
  end

  it 'a home fork local is checked in the home' do
    in_folder do |folder|
      in_home do |home|
        write(home, 'L-nova.md')
        locals(folder, row('nova', "#{home}/L-nova.md"))
        rows = [[:local, '~/L-{name}.md']]
        expect(lines_of(folder, rows: rows, home: home)).to eq([])
      end
    end
  end

  it 'a wrong row to a home fork local shows the full path' do
    in_folder do |folder|
      in_home do |home|
        write(home, 'L-nova.md')
        locals(folder, row('nova', '/moon/nova.md'))
        rows = [[:local, '~/L-{name}.md']]
        expect(lines_of(folder, rows: rows, home: home)).to eq(
          [says(folder, "nova is /moon/nova.md, not #{home}/L-nova.md")]
        )
      end
    end
  end

  it 'a home row is shown as written' do
    in_folder do |folder|
      in_home do |home|
        write(home, 'L-nova.md')
        locals(folder, row('nova', '~/L-nova.md'))
        rows = [[:local, '~/L-{name}.md']]
        expect(lines_of(folder, rows: rows, home: home)).to eq(
          [says(folder, "nova is ~/L-nova.md, not #{home}/L-nova.md")]
        )
      end
    end
  end

  it 'a file of another kind of a config fork is not a row orphan' do
    in_folder do |folder|
      write(folder, 'CLAUDE.md')
      rows = [[:local, '{name}.md'], [:claude, 'CLAUDE.md']]
      expect(lines_of(folder, rows: rows)).to eq([])
    end
  end

  it 'gives a fork local as a fork file' do
    in_folder do |folder|
      locals(folder, row('nova', "#{folder}/CLAUDE.local.nova.md"))
      write(folder, 'CLAUDE.local.nova.md')
      path = "#{folder}/CLAUDE.local.nova.md"
      rows = [[:local, 'CLAUDE.local.{name}.md']]
      expect(described_class.new('fork', folder, rows).files)
        .to eq([[:fork, path, path]])
    end
  end

  it 'a config fork local with no row is reported' do
    in_folder do |folder|
      locals(folder, row('nova', "#{folder}/L-nova.md"))
      write(folder, 'L-nova.md')
      write(folder, 'L-sol.md')
      rows = [[:local, 'L-{name}.md']]
      expect(lines_of(folder, rows: rows)).to eq(
        [says(folder, 'L-sol.md has no row')]
      )
    end
  end

  it 'a fork folder that cannot be listed is locked' do
    in_folder do |folder|
      locals(folder, row('nova', "#{folder}/CLAUDE.local.nova.md"))
      write(folder, 'CLAUDE.local.nova.md', RILEY_NOVA)
      without(folder, 0o311) do
        expect(locked_of(folder)).to eq([folder])
      end
    end
  end

  it 'a fork folder that cannot be listed has no lines' do
    in_folder do |folder|
      locals(folder, row('nova', "#{folder}/CLAUDE.local.nova.md"))
      write(folder, 'CLAUDE.local.nova.md', RILEY_NOVA)
      without(folder, 0o311) do
        expect(lines_of(folder)).to eq([])
      end
    end
  end

  it 'a fork with an unreadable index has no lines' do
    in_folder do |folder|
      locals(folder, row('nova', "#{folder}/CLAUDE.local.nova.md"))
      without(File.join(folder, 'CLAUDE.local.md'), 0o000) do
        expect(lines_of(folder)).to eq([])
      end
    end
  end

  it 'a fork with an unreadable index is locked' do
    in_folder do |folder|
      locals(folder, row('nova', "#{folder}/CLAUDE.local.nova.md"))
      without(File.join(folder, 'CLAUDE.local.md'), 0o000) do
        expect(locked_of(folder)).to eq([File.join(folder, 'CLAUDE.local.md')])
      end
    end
  end

  it 'a fork template folder that cannot be read is locked' do
    in_folder do |folder|
      Dir.mkdir(File.join(folder, 'locals'))
      rows = [[:local, 'locals/{name}.md']]
      locals(folder, row('nova', "#{folder}/locals/nova.md"))
      write(File.join(folder, 'locals'), 'nova.md')
      without(File.join(folder, 'locals'), 0o000) do
        expect(locked_of(folder, rows: rows))
          .to eq([File.join(folder, 'locals')])
      end
    end
  end

  it 'a fork folder that cannot be listed exits 2 and names it' do
    in_folder do |folder|
      locals(folder, row('nova', "#{folder}/CLAUDE.local.nova.md"))
      write(folder, 'CLAUDE.local.nova.md', RILEY_NOVA)
      without(folder, 0o311) do
        expect(run_in(File.dirname(folder), %w[fork moon]))
          .to eq([2, '', "moon cannot be read\n"])
      end
    end
  end

  it 'a fork with an unreadable index exits 2 and names it' do
    in_folder do |folder|
      locals(folder, row('nova', "#{folder}/CLAUDE.local.nova.md"))
      without(File.join(folder, 'CLAUDE.local.md'), 0o000) do
        expect(run_in(File.dirname(folder), %w[fork moon]))
          .to eq([2, '', "moon/CLAUDE.local.md cannot be read\n"])
      end
    end
  end

  it 'an unreadable fork local exits 2 and names it' do
    in_folder do |folder|
      locals(folder, row('nova', "#{folder}/CLAUDE.local.nova.md"))
      write(folder, 'CLAUDE.local.nova.md')
      without(File.join(folder, 'CLAUDE.local.nova.md'), 0o000) do
        expect(run_in(File.dirname(folder), %w[fork moon]))
          .to eq([2, '', "moon/CLAUDE.local.nova.md cannot be read\n"])
      end
    end
  end

  it 'a fork template folder that cannot be read exits 2 and names it' do
    in_folder do |folder|
      root = File.dirname(folder)
      File.write(File.join(root, '.eli.yml'), <<~YAML)
        patterns:
          fork:
            local: "locals/{name}.md"
      YAML
      Dir.mkdir(File.join(folder, 'locals'))
      write(File.join(folder, 'locals'), 'nova.md')
      locals(folder, row('nova', "#{folder}/locals/nova.md"))
      without(File.join(folder, 'locals'), 0o000) do
        expect(run_in(root, %w[fork moon]))
          .to eq([2, '', "moon/locals cannot be read\n"])
      end
    end
  end

  def only_claude(root)
    File.write(File.join(root, '.eli.yml'), <<~YAML)
      patterns:
        fork:
          claude: CLAUDE.md
    YAML
  end

  it 'a fork pattern with only a claude file is clean when it is there' do
    in_folder do |folder|
      root = File.dirname(folder)
      only_claude(root)
      locals(folder, row('nova', "#{folder}/CLAUDE.local.nova.md"))
      write(folder, 'CLAUDE.md')
      expect(run_in(root, %w[fork moon])).to eq([0, '', ''])
    end
  end

  it 'a fork pattern with only a claude file names it when it is missing' do
    in_folder do |folder|
      root = File.dirname(folder)
      only_claude(root)
      locals(folder, row('nova', "#{folder}/CLAUDE.local.nova.md"))
      expect(run_in(root, %w[fork moon]))
        .to eq([1, "moon fork/claude has no file CLAUDE.md\n", ''])
    end
  end
end
