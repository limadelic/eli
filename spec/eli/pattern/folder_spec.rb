require_relative '../../spec_helper'

RSpec.describe Eli::Pattern::Folder do
  before do
    tree('full', have: %i[claude skill agent])
    tree('empty')
    tree('noskill', have: %i[claude agent])
    tree('locked', open: false)
    tree('shut/moon', 'moon', dir: false)
    stat('shut', dir: true, open: false)
    tree('unread', have: %i[claude], read: false)
    tree('gone', dir: false)
    tree('a$\\&b')
    tree('.', 'moon')
    { '/h/CLAUDE.md' => false, '/h' => true, '/' => true }
      .each { |path, dir| stat(path, dir:) }
  end

  def stat(path, dir: false, open: true, exist: false, read: true)
    stub(File).directory?(path) { dir }
    stub(File).executable?(path) { open }
    stub(File).exist?(path) { exist }
    stub(File).readable?(path) { read }
  end

  def tree(name, real = name, have: [], dir: true, open: true, read: true)
    stub(File).expand_path(name) { "/r/#{real}" }
    stat(name, dir: dir, open: open)
    subs(name, real).each { |path| stat(path, dir: dir) }
    files(name, real).each { |k, p| stat(p, exist: have.include?(k), read:) }
  end

  def subs(name, real)
    base = "#{name}/.claude"
    [base, "#{base}/agents", "#{base}/skills", "#{base}/skills/#{real}"]
  end

  def files(name, real)
    {
      claude: "#{name}/CLAUDE.md",
      skill: "#{name}/.claude/skills/#{real}/SKILL.md",
      agent: "#{name}/.claude/agents/#{real}.md"
    }
  end

  def solo_rows
    [
      [:claude, 'CLAUDE.md'],
      [:skill, '.claude/skills/{name}/SKILL.md'],
      [:agent, '.claude/agents/{name}.md']
    ]
  end

  def solo(folder, rows = solo_rows)
    described_class.new('solo', folder, rows, '/h')
  end

  def missing(name, real = name)
    [
      "#{name} solo/claude has no file CLAUDE.md",
      "#{name} solo/skill has no file .claude/skills/#{real}/SKILL.md",
      "#{name} solo/agent has no file .claude/agents/#{real}.md"
    ]
  end

  it 'gives no line for a folder with all its files' do
    expect(solo('full').lines).to eq([])
  end

  it 'gives a line for each missing file in table order' do
    expect(solo('empty').lines).to eq(missing('empty'))
  end

  it 'gives a line for a missing skill only' do
    expect(solo('noskill').lines)
      .to eq(['noskill solo/skill has no file .claude/skills/noskill/SKILL.md'])
  end

  it 'gives a line for a path with a null byte' do
    expect(solo('empty', [[:local, "{name}\0.md"]]).lines)
      .to eq(["empty solo/local has no file empty\0.md"])
  end

  it 'takes the name of the real folder for a dot' do
    expect(solo('.').lines).to eq(missing('.', 'moon'))
  end

  it 'keeps the dollar signs and backslashes of a folder name' do
    expect(solo('a$\\&b').lines).to eq(missing('a$\\&b'))
  end

  it 'gives a line for a home file that is missing' do
    expect(solo('full', [[:claude, '~/CLAUDE.md']]).lines)
      .to eq(['full solo/claude has no file ~/CLAUDE.md'])
  end

  it 'locks a file that is there but cannot be read' do
    expect(solo('unread').locked).to eq(['unread/CLAUDE.md'])
  end

  it 'locks a folder that cannot be entered' do
    expect(solo('locked').locked).to eq(['locked'])
  end

  it 'gives no line for a folder that cannot be entered' do
    expect(solo('locked').lines).to eq([])
  end

  it 'locks a parent folder that cannot be entered' do
    expect(solo('shut/moon', [[:claude, 'CLAUDE.md']]).locked).to eq(['shut'])
  end

  it 'gives no line under a locked parent folder' do
    expect(solo('shut/moon', [[:claude, 'CLAUDE.md']]).lines).to eq([])
  end

  it 'gives the missing lines of a folder that is not there' do
    expect(solo('gone').lines).to eq(missing('gone'))
  end

  it 'locks nothing in a folder that is not there' do
    expect(solo('gone').locked).to eq([])
  end

  it 'gives the files that are there' do
    expect(solo('full', [[:claude, 'CLAUDE.md']]).files)
      .to eq([[:claude, 'full/CLAUDE.md', 'full/CLAUDE.md']])
  end

  it 'gives a line for a row with a null byte in its name' do
    expect(solo('empty', [[:claude, "CLAUDE\0.md"]]).lines)
      .to eq(["empty solo/claude has no file CLAUDE\0.md"])
  end
end
