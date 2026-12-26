require 'fileutils'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Agent::Refs do
  def text(*lines)
    "---\nname: mars\ndescription: Fixture.\n#{lines.join("\n")}\n---\n"
  end

  def skill(dir, name)
    path = File.join(dir, '.claude', 'skills', name, 'SKILL.md')
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, "---\nname: #{name}\ndescription: Fixture.\n---\n")
  end

  def agent(root)
    File.join(root, 'moon', '.claude', 'agents', 'mars.md')
  end

  def check(text, file, home)
    doc = Eli::Agent::Front.new(text, 'agent', file).doc
    described_class.new(doc, file, home).faults
      .map { |fault| "#{fault.line} #{fault.text}" }
  end

  it 'reports a skill of the agent that does not exist' do
    Dir.mktmpdir do |root|
      expect(check(text('skills:', '  - pluto'), agent(root), root))
        .to eq(['5 skills pluto does not exist'])
    end
  end

  it 'finds a skill beside the agent, above it or in home' do
    Dir.mktmpdir do |root|
      home = File.join(root, 'home')
      skill(File.join(root, 'moon'), 'sol')
      skill(root, 'pluto')
      skill(home, 'venus')
      lines = text('skills:', '  - sol', '  - pluto', '  - venus')
      expect(check(lines, agent(root), home)).to eq([])
    end
  end

  it 'does not check an agent outside a .claude/agents folder' do
    Dir.mktmpdir do |root|
      file = File.join(root, 'moon', 'agents', 'mars.md')
      expect(check(text('skills:', '  - pluto'), file, root)).to eq([])
    end
  end

  it 'does not check a skills value that is a number' do
    Dir.mktmpdir do |root|
      expect(check(text('skills: 5'), agent(root), root)).to eq([])
    end
  end

  it 'checks each name of a skills string split by commas' do
    Dir.mktmpdir do |root|
      expect(check(text('skills: pluto, sol'), agent(root), root))
        .to eq(['4 skills pluto does not exist', '4 skills sol does not exist'])
    end
  end

  it 'does not check a list item that is not a string' do
    Dir.mktmpdir do |root|
      lines = text('skills:', '  - 5', '  - pluto')
      expect(check(lines, agent(root), root))
        .to eq(['6 skills pluto does not exist'])
    end
  end

  it 'is clean for an empty skills list' do
    Dir.mktmpdir do |root|
      expect(check(text('skills: []'), agent(root), root)).to eq([])
    end
  end

  it 'does not check an empty skill name or one with a colon' do
    Dir.mktmpdir do |root|
      lines = text('skills:', "  - ''", '  - mars:sol')
      expect(check(lines, agent(root), root)).to eq([])
    end
  end

  it 'does not check a skills list that is an alias' do
    Dir.mktmpdir do |root|
      lines = text('list: &s', '  - pluto', 'skills: *s')
      expect(check(lines, agent(root), root)).to eq([])
    end
  end

  it 'gives a fault for a skill name with a null byte' do
    Dir.mktmpdir do |root|
      expect(check(text('skills: "pluto\\0sol"'), agent(root), root))
        .to eq(["4 skills pluto\0sol does not exist"])
    end
  end

  it 'reads skills after a key that is an alias' do
    Dir.mktmpdir do |root|
      lines = text('base: &mars moon', '*mars: 1', 'skills: pluto')
      expect(check(lines, agent(root), root))
        .to eq(['6 skills pluto does not exist'])
    end
  end

  it 'is clean when the frontmatter does not parse' do
    Dir.mktmpdir do |root|
      expect(check(text('skills: [pluto'), agent(root), root)).to eq([])
    end
  end

  it 'is clean when the frontmatter has a tag' do
    Dir.mktmpdir do |root|
      expect(check(text('skills: !!seq', '  - pluto'), agent(root), root))
        .to eq([])
    end
  end
end
