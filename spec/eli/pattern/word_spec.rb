require 'fileutils'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Pattern::Word do
  FRONT = "---\nname: mars\ndescription: x\n---\n".freeze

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

  it 'gives no lines for an idol with all its files' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        put('mars/CLAUDE.md')
        put('mars/.claude/agents/mars.md', FRONT)
        expect(described_class.new('idol', ['mars']).lines).to eq([])
      end
    end
  end

  it 'gives the missing CLAUDE.md of an idol' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        put('mars/.claude/agents/mars.md', FRONT)
        expect(described_class.new('idol', ['mars']).lines)
          .to eq(['mars idol/claude has no file CLAUDE.md'])
      end
    end
  end

  it 'gives the missing agent of an idol' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        put('mars/CLAUDE.md')
        expect(described_class.new('idol', ['mars']).lines)
          .to eq(['mars idol/agent has no file .claude/agents/mars.md'])
      end
    end
  end

  it 'gives the lines of each folder in the order typed' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        FileUtils.mkdir_p(%w[moon mars])
        expect(described_class.new('solo', %w[moon mars]).lines)
          .to eq(missing('moon') + missing('mars'))
      end
    end
  end

  it 'gives the missing lines of a folder before its hits' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        put('moon/CLAUDE.md', "* moon\n")
        expect(described_class.new('solo', ['moon']).lines)
          .to eq(
            [
              'moon solo/skill has no file .claude/skills/moon/SKILL.md',
              'moon solo/agent has no file .claude/agents/moon.md',
              'moon/CLAUDE.md:1 bullet * must be -'
            ]
          )
      end
    end
  end

  it 'gives the hits of all folders after all the missing lines' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        put('moon/CLAUDE.md', "* moon\n")
        put('mars/CLAUDE.md', "* mars\n")
        expect(described_class.new('solo', %w[moon mars]).lines)
          .to eq(
            missing('moon')[1..] + missing('mars')[1..] +
              [
                'mars/CLAUDE.md:1 bullet * must be -',
                'moon/CLAUDE.md:1 bullet * must be -'
              ]
          )
      end
    end
  end

  it 'keeps the folder as typed in a hit' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        put('moon/CLAUDE.md', "* moon\n")
        expect(described_class.new('solo', ['./moon']).lines)
          .to include('./moon/CLAUDE.md:1 bullet * must be -')
      end
    end
  end

  it 'gives no lines for a solo whose files are all clean' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        front = "---\nname: moon\ndescription: x\n---\n"
        put('moon/CLAUDE.md', "- moon\n")
        put('moon/.claude/skills/moon/SKILL.md', front)
        put('moon/.claude/agents/moon.md', front)
        expect(described_class.new('solo', ['moon']).lines).to eq([])
      end
    end
  end

  def with_dirs
    Dir.mktmpdir do |home|
      Dir.mktmpdir do |proj|
        Dir.chdir(proj) { yield home, proj }
      end
    end
  end

  def home_config(home, text)
    put(File.join(home, '.claude', 'skills', '.eli.yml'), text)
  end

  def proj_config(proj, text)
    put(File.join(proj, '.eli.yml'), text)
  end

  def home_gap
    'kent idol/agent has no file ~/dude/silos/kent/.claude/agents/kent.md'
  end

  DUO_HOME = "patterns:\n  duo:\n    claude: CLAUDE.md\n" \
             "    skill: .claude/skills/{name}/SKILL.md\n".freeze

  it 'works a home pattern next to a project pattern' do
    with_dirs do |home, proj|
      home_config(home, DUO_HOME)
      proj_config(proj, "patterns:\n  trio:\n    claude: CLAUDE.md\n")
      put('moon/CLAUDE.md')
      expect(described_class.new('duo', ['moon'], proj, home).lines)
        .to eq(['moon duo/skill has no file .claude/skills/moon/SKILL.md'])
    end
  end

  it 'the nearest pattern wins over the one above it' do
    with_dirs do |home, proj|
      home_config(home, DUO_HOME)
      proj_config(proj, "patterns:\n  duo:\n    claude: NOTES.md\n")
      put('moon/CLAUDE.md')
      expect(described_class.new('duo', ['moon'], proj, home).lines)
        .to include('moon duo/claude has no file NOTES.md')
    end
  end

  it 'the nearest pattern hides the home one' do
    with_dirs do |home, proj|
      home_config(home, DUO_HOME)
      proj_config(proj, "patterns:\n  duo:\n    claude: NOTES.md\n")
      expect(described_class.new('duo', ['moon'], proj, home).lines)
        .to eq(['moon duo/claude has no file NOTES.md'])
    end
  end

  it 'a config idol gives another path for the agent' do
    with_dirs do |home, proj|
      proj_config(proj, <<~YAML)
        patterns:
          idol:
            claude: CLAUDE.md
            agent: ~/agents/{name}.md
      YAML
      put('kent/CLAUDE.md')
      expect(described_class.new('idol', ['kent'], proj, home).lines)
        .to eq(['kent idol/agent has no file ~/agents/kent.md'])
    end
  end

  it 'a hit in a home agent shows its home path' do
    with_dirs do |home, proj|
      home_config(home, <<~YAML)
        patterns:
          idol:
            claude: CLAUDE.md
            agent: ~/dude/silos/{name}/.claude/agents/{name}.md
      YAML
      agent = File.join(home, 'dude', 'silos', 'kent', '.claude', 'agents')
      put(File.join(agent, 'kent.md'), "---\nname: kent\n---\n")
      put('kent/CLAUDE.md')
      expect(described_class.new('idol', ['kent'], proj, home).lines)
        .to eq(
          [
            '~/dude/silos/kent/.claude/agents/kent.md:1 description missing'
          ]
        )
    end
  end

  it 'a home that does not exist has no home files' do
    with_dirs do |home, proj|
      proj_config(proj, <<~YAML)
        patterns:
          idol:
            claude: CLAUDE.md
            agent: ~/dude/silos/{name}/.claude/agents/{name}.md
      YAML
      put('kent/CLAUDE.md')
      missing = File.join(home, 'none')
      expect(described_class.new('idol', ['kent'], proj, missing).lines)
        .to eq([home_gap])
    end
  end

  it 'an empty home has no home files' do
    with_dirs do |home, proj|
      FileUtils.mkdir_p(home)
      proj_config(proj, <<~YAML)
        patterns:
          idol:
            claude: CLAUDE.md
            agent: ~/dude/silos/{name}/.claude/agents/{name}.md
      YAML
      put('kent/CLAUDE.md')
      expect(described_class.new('idol', ['kent'], proj, home).lines)
        .to eq([home_gap])
    end
  end

  def fork_index(proj, slot)
    put('moon/CLAUDE.local.md', "## Locals\n- nova: #{proj}/moon/#{slot}\n")
  end

  def fork_lines(home, proj, word = 'fork')
    described_class.new(word, ['moon'], proj, home).lines
  end

  it 'a fork local is linted by the local rules' do
    with_dirs do |home, proj|
      fork_index(proj, 'CLAUDE.local.nova.md')
      put('moon/CLAUDE.local.nova.md', <<~MD)
        ## Riley
        - "Fixture."

        ## Rules
        - nova: shipped 2026-12-08
      MD
      expect(fork_lines(home, proj))
        .to eq(['moon/CLAUDE.local.nova.md:5 local/nodate has a date, cut it'])
    end
  end

  it 'a fork local with todo first is linted by the fork rules' do
    with_dirs do |home, proj|
      fork_index(proj, 'CLAUDE.local.nova.md')
      put('moon/CLAUDE.local.nova.md', <<~MD)
        ## Todo
        - nova: Fixture.

        ## Riley
        - "Fixture."
      MD
      expect(fork_lines(home, proj))
        .to eq(
          [
            'moon/CLAUDE.local.nova.md:4 local/shape "## Riley" must be ' \
            'the first section of a fork'
          ]
        )
    end
  end

  it 'a config fork local is linted by the fork rules' do
    with_dirs do |home, proj|
      proj_config(proj, <<~YAML)
        patterns:
          fork:
            local: "L-{name}.md"
      YAML
      fork_index(proj, 'L-nova.md')
      put('moon/L-nova.md', <<~MD)
        # nova

        ## Locals
        - nova: #{proj}/moon/L-nova.md
      MD
      expect(fork_lines(home, proj))
        .to eq(
          [
            'moon/L-nova.md:1 local/shape a fork has no "## Riley"',
            'moon/L-nova.md:3 local/shape "## Locals" is not for a fork, ' \
            'use "## Riley", "## Todo", "## Plans", "## Cards" or "## Rules"'
          ]
        )
    end
  end

  it 'a fork slot file is a fork whatever its name' do
    with_dirs do |home, proj|
      proj_config(proj, <<~YAML)
        patterns:
          fork:
            local: "{name}.md"
      YAML
      fork_index(proj, 'nova.md')
      put('moon/nova.md', "## Rules\n- nova: Fixture.\n")
      expect(fork_lines(home, proj))
        .to eq(['moon/nova.md:1 local/shape a fork has no "## Riley"'])
    end
  end

  it 'a name like a fork is a fork in a local slot of another word' do
    with_dirs do |home, proj|
      proj_config(proj, <<~YAML)
        patterns:
          duo:
            local: "CLAUDE.local.{name}.md"
      YAML
      put('moon/CLAUDE.local.moon.md', "# moon\n\n## Rules\n- moon: Fixture.\n")
      expect(fork_lines(home, proj, 'duo'))
        .to eq(
          [
            'moon/CLAUDE.local.moon.md:1 local/shape a fork has no "## Riley"'
          ]
        )
    end
  end

  it 'a name like a core is a core in a local slot of another word' do
    with_dirs do |home, proj|
      proj_config(proj, <<~YAML)
        patterns:
          duo:
            local: "L-{name}.md"
      YAML
      put('moon/L-moon.md', "# moon\n\n## Rules\n- moon: Fixture.\n")
      expect(fork_lines(home, proj, 'duo')).to eq([])
    end
  end
end
