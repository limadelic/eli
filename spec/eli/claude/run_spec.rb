require 'fileutils'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::CLI do
  include Capture

  around do |example|
    Dir.mktmpdir { |tmp| Dir.chdir(File.realpath(tmp)) { example.run } }
  end

  def dir = Dir.pwd

  def run(args) = run_in(dir, args)

  def put(path, text)
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, text)
  end

  def row(file, line, text) = "#{file}:#{line} #{text}\n"

  def star(file) = row(file, 1, 'bullet * must be -')

  def alien(file, name, folder)
    row(file, 2, "name #{name} is not its folder #{folder}")
  end

  def keyed(file, line)
    row(file, line, 'local/keyed must be "- <key>: <words>"')
  end

  def needy(name, skill)
    "---\nname: #{name}\ndescription: x\nskills:\n  - #{skill}\n---\n"
  end

  def write_kinds
    put('mars/SKILL.md', "---\nname: moon\ndescription: x\n---\n")
    put('mars/CLAUDE.md', "* one\n")
    put('mars/CLAUDE.local.md', "## Rules\n\n- main lane here\n")
  end

  it 'runs a CLAUDE.md in ruby' do
    put('CLAUDE.md', "* one\n")
    expect(run(%w[CLAUDE.md]))
      .to eq([1, row('CLAUDE.md', 1, 'bullet * must be -'), ''])
  end

  it 'reads a CLAUDE.md from its own folder' do
    put('moon/CLAUDE.md', "* one\n")
    expect(run_in("#{dir}/moon", %w[CLAUDE.md]))
      .to eq([1, row('CLAUDE.md', 1, 'bullet * must be -'), ''])
  end

  it 'returns 0 for a clean CLAUDE.md' do
    put('CLAUDE.md', "- one\n")
    expect(run(%w[CLAUDE.md])).to eq([0, '', ''])
  end

  context 'with a listed file that is not open' do
    before { stub(Eli::Local::Walk).open?('CLAUDE.md') { false } }

    it 'names it and returns 2' do
      put('CLAUDE.md', "- one\n")
      expect(run(%w[CLAUDE.md]))
        .to eq([2, '', "CLAUDE.md cannot be read\n"])
    end
  end

  it 'returns 2 and names a missing CLAUDE.md' do
    expect(run(%w[CLAUDE.md])).to eq([2, '', "no file CLAUDE.md\n"])
  end

  it 'reads the files in path order, ignoring case' do
    put('Moon/CLAUDE.md', "* one\n")
    put('mars/CLAUDE.md', "* one\n")
    expect(run(%w[Moon/CLAUDE.md mars/CLAUDE.md]))
      .to eq([1, star('mars/CLAUDE.md') + star('Moon/CLAUDE.md'), ''])
  end

  it 'reads a file given twice with its hits sorted by line and rule' do
    put('CLAUDE.md', "* a [x](mars.md)\n")
    bullet = row('CLAUDE.md', 1, 'bullet * must be -')
    link = row('CLAUDE.md', 1, 'link mars.md does not exist')
    expect(run(%w[CLAUDE.md CLAUDE.md]))
      .to eq([1, bullet * 2 + link * 2, ''])
  end

  it 'checks a skill, a CLAUDE.md and a local in a folder, by path' do
    write_kinds
    out = keyed('mars/CLAUDE.local.md', 3) + star('mars/CLAUDE.md') +
      alien('mars/SKILL.md', 'moon', 'mars')
    expect(run(%w[mars])).to eq([1, out, ''])
  end

  it 'checks a skill and a CLAUDE.md given as two words' do
    write_kinds
    out = star('mars/CLAUDE.md') + alien('mars/SKILL.md', 'moon', 'mars')
    expect(run(%w[mars/SKILL.md mars/CLAUDE.md])).to eq([1, out, ''])
  end

  it 'halts a folder of three kinds on a bad .eli.yml' do
    write_kinds
    put('.eli.yml', "a: [unclosed\n")
    expect(run(%w[mars])).to eq([2, '', ".eli.yml does not parse\n"])
  end

  it 'checks an agent file given by its path with the agent name rules' do
    put('agents/mars.md', "---\nname: mars:sol\ndescription: Fixture.\n---\n")
    expect(run(%w[agents/mars.md]))
      .to eq([1, row('agents/mars.md', 2, 'name mars:sol has a colon'), ''])
  end

  it 'checks a SKILL.md in an agents folder with the skill name rules' do
    put('agents/SKILL.md', "---\nname: pluto\ndescription: Fixture.\n---\n")
    expect(run(%w[agents/SKILL.md]))
      .to eq([1, alien('agents/SKILL.md', 'pluto', 'agents'), ''])
  end

  it 'returns 0 for a folder of three clean kinds' do
    put('mars/SKILL.md', "---\nname: mars\ndescription: x\n---\n")
    put('mars/CLAUDE.md', "- one\n")
    put('mars/CLAUDE.local.md', "## Rules\n\n- moon: a\n")
    expect(run(%w[mars])).to eq([0, '', ''])
  end

  it 'checks an agent md file beside it and skips other md files' do
    put('agents/x.md', "---\ndescription: x\n---\n")
    put('notes/x.md', '')
    expect(run(%w[.])).to eq([1, row('agents/x.md', 1, 'name missing'), ''])
  end

  it 'skips a folder named like an md file in an agents folder' do
    put('agents/mars.md', "---\nname: mars\ndescription: x\n---\n")
    put('agents/pluto.md/notes.txt', '')
    expect(run(%w[agents])).to eq([0, '', ''])
  end

  it 'checks the skills of an agent from its own folder' do
    put('moon/.claude/agents/mars.md', needy('mars', 'pluto'))
    expect(run_in("#{dir}/moon/.claude/agents", %w[mars.md]))
      .to eq([1, row('mars.md', 5, 'skills pluto does not exist'), ''])
  end

  it 'does not check the skills of a skill' do
    put('moon/SKILL.md', needy('moon', 'pluto'))
    expect(run(%w[moon/SKILL.md])).to eq([0, '', ''])
  end

  it 'does not check the skills of a SKILL.md in an agents folder' do
    put('moon/.claude/agents/SKILL.md', needy('agents', 'pluto'))
    expect(run_in("#{dir}/moon/.claude/agents", %w[SKILL.md]))
      .to eq([0, '', ''])
  end

  it 'shows a null byte in a link target as \0' do
    put('CLAUDE.md', "- [a](a\0b.md)\n")
    expect(run(%w[CLAUDE.md]))
      .to eq([1, row('CLAUDE.md', 1, 'link a\\0b.md does not exist'), ''])
  end

  it 'lints a skill at any path as a skill by its slot' do
    put('notes.md', "---\nname: #{File.basename(dir)}\n---\n")
    slot = [:skill, "#{dir}/notes.md"]
    found = Eli::Claude::Run.new([], dir, dir).hits([slot])
    expect(found.map(&:to_s)).to eq(["#{dir}/notes.md:1 description missing"])
  end
end

RSpec.describe Eli::Claude::Run do
  subject(:run) { described_class.new(files, '/proj', '/home') }

  let(:files) { %w[mars/SKILL.md moon/SKILL.md] }
  let(:pairs) { files.map { |file| [:skill, file] } }
  let(:stack) { Object.new }
  let(:skills) { Object.new }
  let(:hits) { {} }
  let(:halted) { false }
  let(:unknown) { false }
  let(:lint_count) { 2 }

  before do
    stub(Eli::Settings::Stack).new('/proj', '/home') { stack }
    stub(Eli::Claude::Skills).new(stack, '/home') { skills }
    stub(Eli::Local::Walk).present? { true }
    stub(Eli::Local::Walk).open? { true }
    stub(Eli::Local::Order).memo { {} }
    stub(stack).notes { [] }
    stub(stack).halted? { halted }
    stub(stack).unknown? { unknown }
    mock(skills).hits(anything, anything) { |_, f| hits.fetch(f, []) }
      .times(lint_count)
  end

  def hit(rank) = Object.new.tap { |item| stub(item).key { [rank] } }

  context 'with hits out of order' do
    let(:late) { hit(2) }
    let(:early) { hit(1) }
    let(:hits) { { files[0] => [late], files[1] => [early] } }

    it('sorts the hits by key') { expect(run.hits(pairs)).to eq([early, late]) }
  end

  context 'when halted' do
    let(:halted) { true }
    let(:lint_count) { 0 }

    it('returns 2 and lints nothing') { expect(run.code).to eq(2) }
  end

  context 'with an unknown key' do
    let(:unknown) { true }

    it('returns 2') { expect(run.code).to eq(2) }
  end

  it('returns 0 for a clean file') { expect(run.code).to eq(0) }
end
