require 'fileutils'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Pattern::Word do
  def missing(folder)
    [
      "#{folder} solo/claude has no file CLAUDE.md",
      "#{folder} solo/skill has no file .claude/skills/#{folder}/SKILL.md",
      "#{folder} solo/agent has no file .claude/agents/#{folder}.md"
    ]
  end

  def put(path)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, "x\n")
  end

  it 'gives no lines for an idol with all its files' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        put('mars/CLAUDE.md')
        put('mars/.claude/agents/mars.md')
        expect(described_class.new('idol', ['mars']).lines).to eq([])
      end
    end
  end

  it 'gives the missing CLAUDE.md of an idol' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        put('mars/.claude/agents/mars.md')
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

  it 'gives no lines when no folder is typed' do
    expect(described_class.new('solo', []).lines).to eq([])
  end

  it 'gives the lines of a file typed in place of a folder' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        File.write('plain.md', "x\n")
        expect(described_class.new('solo', ['plain.md']).lines)
          .to eq(missing('plain.md'))
      end
    end
  end

  it 'gives the lines of a folder that does not exist' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        expect(described_class.new('solo', ['nope']).lines)
          .to eq(missing('nope'))
      end
    end
  end
end
