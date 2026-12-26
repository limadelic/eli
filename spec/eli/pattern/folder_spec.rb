require 'fileutils'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Pattern::Folder do
  def lines(folder)
    rows = Eli::Pattern::Table.of('solo')
    described_class.new('solo', folder, rows).lines
  end

  def put(*paths)
    paths.each do |path|
      FileUtils.mkdir_p(File.dirname(path))
      File.write(path, "x\n")
    end
  end

  it 'gives no line for a folder with all its files' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        put('moon/CLAUDE.md')
        put('moon/.claude/skills/moon/SKILL.md')
        put('moon/.claude/agents/moon.md')
        expect(lines('moon')).to eq([])
      end
    end
  end

  it 'gives a line for each missing file in table order' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        FileUtils.mkdir('moon')
        expect(lines('moon'))
          .to eq(
            [
              'moon solo/claude has no file CLAUDE.md',
              'moon solo/skill has no file .claude/skills/moon/SKILL.md',
              'moon solo/agent has no file .claude/agents/moon.md'
            ]
          )
      end
    end
  end

  it 'gives a line for a missing skill only' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        put('moon/CLAUDE.md', 'moon/.claude/agents/moon.md')
        expect(lines('moon'))
          .to eq(['moon solo/skill has no file .claude/skills/moon/SKILL.md'])
      end
    end
  end

  it 'gives a line for a path with a null byte' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        FileUtils.mkdir('moon')
        rows = [[:local, "{name}\0.md"]]
        expect(described_class.new('solo', 'moon', rows).lines)
          .to eq(["moon solo/local has no file moon\0.md"])
      end
    end
  end

  it 'takes the name of the real folder for a dot' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        FileUtils.mkdir('moon')
        Dir.chdir('moon') do
          expect(lines('.'))
            .to eq(
              [
                '. solo/claude has no file CLAUDE.md',
                '. solo/skill has no file .claude/skills/moon/SKILL.md',
                '. solo/agent has no file .claude/agents/moon.md'
              ]
            )
        end
      end
    end
  end

  it 'keeps the dollar signs of a folder name' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        FileUtils.mkdir('a$b')
        expect(lines('a$b'))
          .to include(
            'a$b solo/skill has no file .claude/skills/a$b/SKILL.md',
            'a$b solo/agent has no file .claude/agents/a$b.md'
          )
      end
    end
  end
end
