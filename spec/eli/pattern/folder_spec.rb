require 'fileutils'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Pattern::Folder do
  around do |example|
    Dir.mktmpdir do |root|
      Dir.chdir(File.realpath(root)) { example.run }
    end
  end

  def lines(folder, rows = Eli::Pattern::Table.of('solo'))
    described_class.new('solo', folder, rows).lines
  end

  def missing(folder, name = folder)
    [
      "#{folder} solo/claude has no file CLAUDE.md",
      "#{folder} solo/skill has no file .claude/skills/#{name}/SKILL.md",
      "#{folder} solo/agent has no file .claude/agents/#{name}.md"
    ]
  end

  def put(name, text)
    FileUtils.mkdir_p(File.dirname(name))
    File.write(name, text)
  end

  def inside(name) = Dir.chdir(name) { yield }

  it 'gives no line for a folder with all its files' do
    put('moon/CLAUDE.md', "x\n")
    put('moon/.claude/skills/moon/SKILL.md', "x\n")
    put('moon/.claude/agents/moon.md', "x\n")
    expect(lines('moon')).to eq([])
  end

  it 'gives a line for each missing file in table order' do
    Dir.mkdir('moon')
    expect(lines('moon')).to eq(missing('moon'))
  end

  it 'gives a line for a missing skill only' do
    put('moon/CLAUDE.md', "x\n")
    put('moon/.claude/agents/moon.md', "x\n")
    expect(lines('moon'))
      .to eq(['moon solo/skill has no file .claude/skills/moon/SKILL.md'])
  end

  it 'gives a line for a path with a null byte' do
    Dir.mkdir('moon')
    rows = [[:local, "{name}\0.md"]]
    expect(lines('moon', rows)).to eq(["moon solo/local has no file moon\0.md"])
  end

  it 'takes the name of the real folder for a dot' do
    Dir.mkdir('moon')
    inside('moon') { expect(lines('.')).to eq(missing('.', 'moon')) }
  end

  it 'keeps the dollar signs of a folder name' do
    Dir.mkdir('a$b')
    skill = 'a$b solo/skill has no file .claude/skills/a$b/SKILL.md'
    agent = 'a$b solo/agent has no file .claude/agents/a$b.md'
    expect(lines('a$b')).to include(skill, agent)
  end

  context 'with the disk stubbed' do
    before { stub(File).directory?('moon/CLAUDE.md') { false } }

    def at(rows, folder = 'moon', home = '/h')
      described_class.new('solo', folder, rows, home)
    end

    def dir(path, open: true)
      stub(File).directory?(path) { true }
      stub(File).executable?(path) { open }
    end

    def gone(*paths)
      paths.each { |path| stub(File).directory?(path) { false } }
    end

    def absent(*paths)
      paths.each { |path| stub(File).exist?(path) { false } }
    end

    def present(path)
      stub(File).exist?(path) { true }
    end

    def unreadable(path)
      present(path)
      stub(File).readable?(path) { false }
    end

    def home_gone
      gone('/h/CLAUDE.md')
      dir('/h')
      dir('/')
      absent('/h/CLAUDE.md')
    end

    def stuck_parent
      gone('a/moon/CLAUDE.md', 'a/moon')
      dir('a', open: false)
    end

    def gone_moon
      gone('moon', 'moon/.claude', 'moon/.claude/agents', 'moon/.claude/skills')
      gone('moon/.claude/skills/moon', 'moon/.claude/skills/moon/SKILL.md')
      gone('moon/.claude/agents/moon.md')
      absent('moon/CLAUDE.md', 'moon/.claude/skills/moon/SKILL.md')
      absent('moon/.claude/agents/moon.md')
    end

    it 'gives a line for a home file that is missing' do
      home_gone
      expect(at([[:claude, '~/CLAUDE.md']]).lines)
        .to eq(['moon solo/claude has no file ~/CLAUDE.md'])
    end

    it 'locks a file that is there but cannot be read' do
      dir('moon')
      unreadable('moon/CLAUDE.md')
      expect(at([[:claude, 'CLAUDE.md']]).locked).to eq(['moon/CLAUDE.md'])
    end

    it 'locks a folder that cannot be entered' do
      dir('moon', open: false)
      expect(at([[:claude, 'CLAUDE.md']]).locked).to eq(['moon'])
    end

    it 'gives no line for a folder that cannot be entered' do
      dir('moon', open: false)
      expect(at([[:claude, 'CLAUDE.md']]).lines).to eq([])
    end

    it 'locks a parent folder that cannot be entered' do
      stuck_parent
      expect(at([[:claude, 'CLAUDE.md']], 'a/moon').locked).to eq(['a'])
    end

    it 'gives no line under a locked parent folder' do
      stuck_parent
      expect(at([[:claude, 'CLAUDE.md']], 'a/moon').lines).to eq([])
    end

    it 'gives the missing lines of a folder that is not there' do
      gone_moon
      expect(lines('moon')).to eq(missing('moon'))
    end

    it 'locks nothing in a folder that is not there' do
      gone_moon
      expect(at([[:claude, 'CLAUDE.md']]).locked).to eq([])
    end

    it 'gives the files that are there' do
      dir('moon')
      present('moon/CLAUDE.md')
      expect(at([[:claude, 'CLAUDE.md']]).files)
        .to eq([[:claude, 'moon/CLAUDE.md', 'moon/CLAUDE.md']])
    end

    it 'gives a line for a row with a null byte in its name' do
      expect(at([[:claude, "CLAUDE\0.md"]]).lines)
        .to eq(["moon solo/claude has no file CLAUDE\0.md"])
    end
  end
end
