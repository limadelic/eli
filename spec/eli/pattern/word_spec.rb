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
        expect(described_class.new('idol', ['mars']).lines).to eq(
          ['mars idol/claude has no file CLAUDE.md']
        )
      end
    end
  end

  it 'gives the missing agent of an idol' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        put('mars/CLAUDE.md')
        expect(described_class.new('idol', ['mars']).lines).to eq(
          ['mars idol/agent has no file .claude/agents/mars.md']
        )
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
        expect(described_class.new('solo', ['moon']).lines).to eq(
          [
            'moon solo/skill has no file .claude/skills/moon/SKILL.md',
            'moon solo/agent has no file .claude/agents/moon.md',
            'moon/CLAUDE.md:1 bullet * > -'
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
        expect(described_class.new('solo', %w[moon mars]).lines).to eq(
          missing('moon')[1..] + missing('mars')[1..] +
            ['mars/CLAUDE.md:1 bullet * > -', 'moon/CLAUDE.md:1 bullet * > -']
        )
      end
    end
  end

  it 'keeps the folder as typed in a hit' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        put('moon/CLAUDE.md', "* moon\n")
        expect(described_class.new('solo', ['./moon']).lines)
          .to include('./moon/CLAUDE.md:1 bullet * > -')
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

  def project_config(proj, text)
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
      project_config(proj, "patterns:\n  trio:\n    claude: CLAUDE.md\n")
      put('moon/CLAUDE.md')
      expect(described_class.new('duo', ['moon'], proj, home).lines).to eq(
        ['moon duo/skill has no file .claude/skills/moon/SKILL.md']
      )
    end
  end

  it 'the nearest pattern wins over the one above it' do
    with_dirs do |home, proj|
      home_config(home, DUO_HOME)
      project_config(proj, "patterns:\n  duo:\n    claude: NOTES.md\n")
      put('moon/CLAUDE.md')
      expect(described_class.new('duo', ['moon'], proj, home).lines)
        .to include('moon duo/claude has no file NOTES.md')
    end
  end

  it 'the nearest pattern hides the home one' do
    with_dirs do |home, proj|
      home_config(home, DUO_HOME)
      project_config(proj, "patterns:\n  duo:\n    claude: NOTES.md\n")
      expect(described_class.new('duo', ['moon'], proj, home).lines).to eq(
        ['moon duo/claude has no file NOTES.md']
      )
    end
  end

  it 'a config idol gives another path for the agent' do
    with_dirs do |home, proj|
      project_config(proj, <<~YAML)
        patterns:
          idol:
            claude: CLAUDE.md
            agent: ~/agents/{name}.md
      YAML
      put('kent/CLAUDE.md')
      expect(described_class.new('idol', ['kent'], proj, home).lines).to eq(
        ['kent idol/agent has no file ~/agents/kent.md']
      )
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
      expect(described_class.new('idol', ['kent'], proj, home).lines).to eq(
        ['~/dude/silos/kent/.claude/agents/kent.md:1 description missing']
      )
    end
  end

  it 'a home that does not exist has no home files' do
    with_dirs do |home, proj|
      project_config(proj, <<~YAML)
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
      project_config(proj, <<~YAML)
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
end
