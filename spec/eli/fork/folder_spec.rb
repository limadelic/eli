require 'fileutils'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Fork::Folder do
  include Capture

  around do |example|
    Dir.mktmpdir do |tmp|
      Dir.chdir(File.realpath(tmp)) do
        FileUtils.mkdir_p(%w[moon home])
        example.run
      end
    end
  end

  def dir = Dir.pwd

  def moon = "#{dir}/moon"

  def home = "#{dir}/home"

  def index = "#{moon}/CLAUDE.local.md"

  def nova = "#{moon}/CLAUDE.local.nova.md"

  def locals_dir = "#{moon}/locals"

  def riley = "## Riley\n- \"Fixture.\"\n\n## Rules\n- nova: Fixture.\n"

  def template = [[:local, 'locals/{name}.md']]

  def home_rows = [[:local, '~/L-{name}.md']]

  def put(path, text = "# Fixture\n")
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end

  def locals(*rows)
    put(index, "## Locals\n#{rows.join}")
  end

  def row(name, path) = "- #{name}: #{path}\n"

  def want(file) = "#{moon}/#{file}"

  def says(text) = "#{moon} fork/local #{text}"

  def nova_at(path) = says("nova is #{path}, not #{nova}")

  def fork_of(rows: [[:local, 'CLAUDE.local.{name}.md']], home: Dir.home)
    described_class.new('fork', moon, rows, home)
  end

  def run_fork = run_in(dir, %w[fork moon])

  def unread(path) = [2, '', "#{path} cannot be read\n"]

  def pattern(key, value)
    put('.eli.yml', "patterns:\n  fork:\n    #{key}: #{value}\n")
  end

  def without(path, mode)
    kept = File.stat(path).mode & 0o7777
    File.chmod(mode, path)
    yield
  ensure
    File.chmod(kept, path)
  end

  it 'a fork with its local is clean' do
    locals(row('nova', nova))
    put(nova)
    expect(fork_of.lines).to eq([])
  end

  it 'a relative path in a row is reported' do
    locals(row('nova', 'CLAUDE.local.nova.md'))
    put(nova)
    expect(fork_of.lines).to eq([nova_at('CLAUDE.local.nova.md')])
  end

  it 'a fork name with a null byte has no file' do
    locals(row("a\0b", "#{moon}/CLAUDE.local.a\0b.md"))
    expect(fork_of.lines).to eq([says("has no file CLAUDE.local.a\0b.md")])
  end

  it 'gives no line for a non-local row with a null byte in its name' do
    rows = [[:local, 'CLAUDE.local.{name}.md'], [:claude, "CLAUDE\0.md"]]
    expect(fork_of(rows: rows, home: moon).lines).to eq([])
  end

  it 'a fork named two times is reported once' do
    line = row('nova', nova)
    locals(line, line)
    expect(fork_of.lines).to eq([says('has no file CLAUDE.local.nova.md')])
  end

  it 'a path through a linked folder is right' do
    File.symlink(moon, "#{dir}/mond")
    locals(row('nova', "#{dir}/mond/CLAUDE.local.nova.md"))
    put(nova)
    expect(fork_of.lines).to eq([])
  end

  it 'a folder with the name of a fork local is not one' do
    put(want('CLAUDE.local.sol.md/notes.md'))
    expect(fork_of.lines).to eq([])
  end

  it 'a folder with no local is clean' do
    put(want('CLAUDE.md'), "# Moon\n")
    expect(fork_of.lines).to eq([])
  end

  it 'a local with no locals section is clean' do
    put(index, "## Rules\n- moon: Fixture.\n")
    expect(fork_of.lines).to eq([])
  end

  it 'a fork local when there is no locals section is reported' do
    put(index, "## Rules\n- moon: Fixture.\n")
    put(want('CLAUDE.local.sol.md'))
    expect(fork_of.lines).to eq([says('CLAUDE.local.sol.md has no row')])
  end

  it 'a fork local with no row comes before the path lines' do
    locals(row('nova', '/moon/nova.md'))
    put(nova)
    put(want('CLAUDE.local.sol.md'))
    found = [says('CLAUDE.local.sol.md has no row'), nova_at('/moon/nova.md')]
    expect(fork_of.lines).to eq(found)
  end

  it 'a row with another path is reported' do
    locals(row('nova', '/moon/nova.md'))
    put(nova)
    expect(fork_of.lines).to eq([nova_at('/moon/nova.md')])
  end

  it 'a fork row with no file is reported' do
    locals(row('nova', nova))
    expect(fork_of.lines).to eq([says('has no file CLAUDE.local.nova.md')])
  end

  it 'a config fork local is checked' do
    rows = [[:local, 'L-{name}.md']]
    locals(row('nova', want('L-nova.md')))
    expect(fork_of(rows: rows).lines).to eq([says('has no file L-nova.md')])
  end

  it 'a home fork local is checked in the home' do
    put("#{home}/L-nova.md")
    locals(row('nova', "#{home}/L-nova.md"))
    expect(fork_of(rows: home_rows, home: home).lines).to eq([])
  end

  it 'a wrong row to a home fork local shows the full path' do
    put("#{home}/L-nova.md")
    locals(row('nova', '/moon/nova.md'))
    expect(fork_of(rows: home_rows, home: home).lines)
      .to eq([says("nova is /moon/nova.md, not #{home}/L-nova.md")])
  end

  it 'a home row is shown as written' do
    put("#{home}/L-nova.md")
    locals(row('nova', '~/L-nova.md'))
    expect(fork_of(rows: home_rows, home: home).lines)
      .to eq([says("nova is ~/L-nova.md, not #{home}/L-nova.md")])
  end

  it 'a file of another kind of a config fork is not a row orphan' do
    put(want('CLAUDE.md'))
    rows = [[:local, '{name}.md'], [:claude, 'CLAUDE.md']]
    expect(fork_of(rows: rows).lines).to eq([])
  end

  it 'gives a fork local as a fork file' do
    locals(row('nova', nova))
    put(nova)
    expect(fork_of.files).to eq([[:fork, nova, nova]])
  end

  it 'a config fork local with no row is reported' do
    locals(row('nova', want('L-nova.md')))
    put(want('L-nova.md'))
    put(want('L-sol.md'))
    expect(fork_of(rows: [[:local, 'L-{name}.md']]).lines)
      .to eq([says('L-sol.md has no row')])
  end

  it 'a fork folder that cannot be listed is locked' do
    locals(row('nova', nova))
    put(nova, riley)
    without(moon, 0o311) do
      expect(fork_of.locked).to eq([moon])
    end
  end

  it 'a fork folder that cannot be listed has no lines' do
    locals(row('nova', nova))
    put(nova, riley)
    without(moon, 0o311) do
      expect(fork_of.lines).to eq([])
    end
  end

  it 'a fork with an unreadable index has no lines' do
    locals(row('nova', nova))
    without(index, 0o000) do
      expect(fork_of.lines).to eq([])
    end
  end

  it 'a fork with an unreadable index is locked' do
    locals(row('nova', nova))
    without(index, 0o000) do
      expect(fork_of.locked).to eq([index])
    end
  end

  it 'a fork template folder that cannot be read is locked' do
    put(want('locals/nova.md'))
    locals(row('nova', want('locals/nova.md')))
    without(locals_dir, 0o000) do
      expect(fork_of(rows: template).locked).to eq([locals_dir])
    end
  end

  it 'a fork folder that cannot be listed exits 2 and names it' do
    locals(row('nova', nova))
    put(nova, riley)
    without(moon, 0o311) do
      expect(run_fork).to eq([2, '', "moon cannot be read\n"])
    end
  end

  it 'a fork with an unreadable index exits 2 and names it' do
    locals(row('nova', nova))
    without(index, 0o000) do
      expect(run_fork)
        .to eq([2, '', "moon/CLAUDE.local.md cannot be read\n"])
    end
  end

  it 'an unreadable fork local exits 2 and names it' do
    locals(row('nova', nova))
    put(nova)
    without(nova, 0o000) do
      expect(run_fork).to eq(unread('moon/CLAUDE.local.nova.md'))
    end
  end

  it 'a fork template folder that cannot be read exits 2 and names it' do
    pattern('local', '"locals/{name}.md"')
    put(want('locals/nova.md'))
    locals(row('nova', want('locals/nova.md')))
    without(locals_dir, 0o000) { expect(run_fork).to eq(unread('moon/locals')) }
  end

  it 'a fork pattern with only a claude file is clean when it is there' do
    pattern('claude', 'CLAUDE.md')
    locals(row('nova', nova))
    put(want('CLAUDE.md'))
    expect(run_fork).to eq([0, '', ''])
  end

  it 'a fork pattern with only a claude file names it when it is missing' do
    pattern('claude', 'CLAUDE.md')
    locals(row('nova', nova))
    expect(run_fork)
      .to eq([1, "moon fork/claude has no file CLAUDE.md\n", ''])
  end
end
