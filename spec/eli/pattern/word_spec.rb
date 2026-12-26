require 'fileutils'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Pattern::Word do
  FRONT = "---\nname: mars\ndescription: x\n---\n".freeze

  around do |example|
    Dir.mktmpdir do |dir|
      FileUtils.mkdir_p(%W[#{dir}/home #{dir}/proj])
      Dir.chdir("#{dir}/proj") { example.run }
    end
  end

  def proj = Dir.pwd
  def home = File.expand_path('../home')
  def skills = "#{home}/.claude/skills"

  def missing(folder)
    [
      "#{folder} solo/claude has no file CLAUDE.md",
      "#{folder} solo/skill has no file .claude/skills/#{folder}/SKILL.md",
      "#{folder} solo/agent has no file .claude/agents/#{folder}.md"
    ]
  end

  def put(path, body = "x\n")
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, body)
  end

  def pattern(dir, word, slots)
    rows = slots.map { |slot, path| "    #{slot}: #{path}\n" }
    put("#{dir}/.eli.yml", "patterns:\n  #{word}:\n#{rows.join}")
  end

  def hit(file, line) = "#{file}:#{line} bullet * must be -"

  def no_riley(file, line)
    "#{file}:#{line} local/shape a fork has no \"## Riley\""
  end

  def riley_first(file, line)
    "#{file}:#{line} local/shape \"## Riley\" must be " \
      'the first section of a fork'
  end

  def home_gap
    'kent idol/agent has no file ~/.kent/kent.md'
  end

  def no_locals(file, line)
    "#{file}:#{line} local/shape \"## Locals\" is not for a fork, " \
      'use "## Riley", "## Todo", "## Plans", "## Cards" or "## Rules"'
  end

  def locals(slot) = "## Locals\n- nova: #{proj}/moon/#{slot}\n"
  def nova(text) = put('moon/CLAUDE.local.nova.md', text)

  def fork_lines(word = 'fork')
    described_class.new(word, ['moon'], proj, home).lines
  end

  it 'gives no lines for an idol with all its files' do
    put('mars/CLAUDE.md')
    put('mars/.claude/agents/mars.md', FRONT)
    expect(described_class.new('idol', ['mars']).lines).to eq([])
  end

  it 'gives the missing CLAUDE.md of an idol' do
    put('mars/.claude/agents/mars.md', FRONT)
    expect(described_class.new('idol', ['mars']).lines)
      .to eq(['mars idol/claude has no file CLAUDE.md'])
  end

  it 'gives the missing agent of an idol' do
    put('mars/CLAUDE.md')
    expect(described_class.new('idol', ['mars']).lines)
      .to eq(['mars idol/agent has no file .claude/agents/mars.md'])
  end

  it 'gives the lines of each folder in the order typed' do
    FileUtils.mkdir_p(%w[moon mars])
    expect(described_class.new('solo', %w[moon mars]).lines)
      .to eq(missing('moon') + missing('mars'))
  end

  it 'gives the missing lines of a folder before its hits' do
    put('moon/CLAUDE.md', "* moon\n")
    expect(described_class.new('solo', ['moon']).lines)
      .to eq(missing('moon')[1..] + [hit('moon/CLAUDE.md', 1)])
  end

  it 'gives the hits of all folders after all the missing lines' do
    put('moon/CLAUDE.md', "* moon\n")
    put('mars/CLAUDE.md', "* mars\n")
    hits = [hit('mars/CLAUDE.md', 1), hit('moon/CLAUDE.md', 1)]
    expect(described_class.new('solo', %w[moon mars]).lines)
      .to eq(missing('moon')[1..] + missing('mars')[1..] + hits)
  end

  it 'keeps the folder as typed in a hit' do
    put('moon/CLAUDE.md', "* moon\n")
    expect(described_class.new('solo', ['./moon']).lines)
      .to include(hit('./moon/CLAUDE.md', 1))
  end

  it 'gives no lines for a solo whose files are all clean' do
    front = "---\nname: moon\ndescription: x\n---\n"
    put('moon/CLAUDE.md', "- moon\n")
    put('moon/.claude/skills/moon/SKILL.md', front)
    put('moon/.claude/agents/moon.md', front)
    expect(described_class.new('solo', ['moon']).lines).to eq([])
  end

  it 'works a home pattern next to a project pattern' do
    pattern(skills, 'duo', claude: 'CLAUDE.md', skill: '.{name}/SKILL.md')
    pattern(proj, 'trio', claude: 'CLAUDE.md')
    put('moon/CLAUDE.md')
    expect(described_class.new('duo', ['moon'], proj, home).lines)
      .to eq(['moon duo/skill has no file .moon/SKILL.md'])
  end

  it 'the nearest pattern wins over the one above it' do
    pattern(skills, 'duo', claude: 'CLAUDE.md', skill: '.{name}/SKILL.md')
    pattern(proj, 'duo', claude: 'NOTES.md')
    put('moon/CLAUDE.md')
    expect(described_class.new('duo', ['moon'], proj, home).lines)
      .to include('moon duo/claude has no file NOTES.md')
  end

  it 'the nearest pattern hides the home one' do
    pattern(skills, 'duo', claude: 'CLAUDE.md', skill: '.{name}/SKILL.md')
    pattern(proj, 'duo', claude: 'NOTES.md')
    expect(described_class.new('duo', ['moon'], proj, home).lines)
      .to eq(['moon duo/claude has no file NOTES.md'])
  end

  it 'a config idol gives another path for the agent' do
    pattern(proj, 'idol', claude: 'CLAUDE.md', agent: '~/agents/{name}.md')
    put('kent/CLAUDE.md')
    expect(described_class.new('idol', ['kent'], proj, home).lines)
      .to eq(['kent idol/agent has no file ~/agents/kent.md'])
  end

  it 'a hit in a home agent shows its home path' do
    pattern(skills, 'idol', claude: 'CLAUDE.md', agent: '~/agents/{name}.md')
    put("#{home}/agents/kent.md", "---\nname: kent\n---\n")
    put('kent/CLAUDE.md')
    expect(described_class.new('idol', ['kent'], proj, home).lines)
      .to eq(['~/agents/kent.md:1 description missing'])
  end

  it 'a home that does not exist has no home files' do
    pattern(proj, 'idol', claude: 'CLAUDE.md', agent: '~/.{name}/{name}.md')
    put('kent/CLAUDE.md')
    expect(described_class.new('idol', ['kent'], proj, "#{home}/none").lines)
      .to eq([home_gap])
  end

  it 'an empty home has no home files' do
    pattern(proj, 'idol', claude: 'CLAUDE.md', agent: '~/.{name}/{name}.md')
    put('kent/CLAUDE.md')
    expect(described_class.new('idol', ['kent'], proj, home).lines)
      .to eq([home_gap])
  end

  it 'a fork local is linted by the local rules' do
    put('moon/CLAUDE.local.md', locals('CLAUDE.local.nova.md'))
    nova("## Riley\n- \"a\"\n\n## Rules\n- nova: shipped 2026-12-08\n")
    expect(fork_lines)
      .to eq(['moon/CLAUDE.local.nova.md:5 local/nodate has a date, cut it'])
  end

  it 'a fork local with todo first is linted by the fork rules' do
    put('moon/CLAUDE.local.md', locals('CLAUDE.local.nova.md'))
    nova("## Todo\n- nova: Fixture.\n\n## Riley\n- \"a\"\n")
    expect(fork_lines)
      .to eq([riley_first('moon/CLAUDE.local.nova.md', 4)])
  end

  it 'a config fork local is linted by the fork rules' do
    pattern(proj, 'fork', local: 'L-{name}.md')
    put('moon/CLAUDE.local.md', locals('L-nova.md'))
    put('moon/L-nova.md', "# nova\n\n#{locals('L-nova.md')}")
    expect(fork_lines)
      .to eq([no_riley('moon/L-nova.md', 1), no_locals('moon/L-nova.md', 3)])
  end

  it 'a fork slot file is a fork whatever its name' do
    pattern(proj, 'fork', local: '"{name}.md"')
    put('moon/CLAUDE.local.md', locals('nova.md'))
    put('moon/nova.md', "## Rules\n- nova: Fixture.\n")
    expect(fork_lines).to eq([no_riley('moon/nova.md', 1)])
  end

  it 'a name like a fork is a fork in a local slot of another word' do
    pattern(proj, 'duo', local: 'CLAUDE.local.{name}.md')
    put('moon/CLAUDE.local.moon.md', "# moon\n\n## Rules\n- moon: Fixture.\n")
    expect(fork_lines('duo'))
      .to eq([no_riley('moon/CLAUDE.local.moon.md', 1)])
  end

  it 'a name like a core is a core in a local slot of another word' do
    pattern(proj, 'duo', local: 'L-{name}.md')
    put('moon/L-moon.md', "# moon\n\n## Rules\n- moon: Fixture.\n")
    expect(fork_lines('duo')).to eq([])
  end
end
