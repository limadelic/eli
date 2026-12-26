require_relative '../../spec_helper'

RSpec.describe Eli::Pattern::Word do
  before do
    stub(Eli::Pattern::Table).of('fork', [:pat]) {
      [[:local, 'CLAUDE.local.{name}.md']]
    }
    stub(Eli::Pattern::Table).of('solo', [:pat]) { [[:claude, 'CLAUDE.md']] }
    usage([], ['usage: fork needs a folder'])
    usage(%w[clean])
    usage(%w[moon sun])
    usage(%w[hits more])
    usage(%w[halt])
    usage(%w[unknown])
    usage(%w[locked])
    usage(%w[wide])
    usage(%w[both])
    usage(%w[ctl])
    usage(%w[ctl2])
    usage(%w[ctl3], ["usage: fork needs a\x07"])
    usage(%w[notes])
    usage(%w[solo], [], 'solo')
    run('/bad', note: "note\n")
    run('/clean')
    run('/two')
    run(
      '/hits',
      hits: [hit('disk/x', 'shown/a.md'), hit('disk/y', 'shown/b.md')]
    )
    run('/halt', halted: true)
    run('/unknown', unknown: true)
    run('/locked')
    run('/wide', wide: ['wide/CLAUDE.md'])
    run('/both', wide: ['both/b'])
    run('/ctl')
    run('/ctlerr')
    run('/ctlusage')
    run('/notes', note: "note\n")
    run('/solo')
    folder('clean')
    folder('moon', lines: ['moon has no file a'])
    folder('sun', lines: ['sun has no file b'])
    folder(
      'hits', lines: ['hits has no file a'],
      files: [[:fork, 'disk/x', 'shown/a.md']]
    )
    folder('more', files: [[:fork, 'disk/y', 'shown/b.md']])
    folder('halt', lines: ['halt has no file a'])
    folder('unknown', lines: ['unknown has no file a'])
    folder('locked', locked: ['locked/CLAUDE.local.md'])
    folder('wide')
    folder('both', locked: ['both/a'])
    folder('ctl', lines: ["ctl has no file a\x07"])
    folder('ctl2', locked: ["ctl2/a\x07.md"])
    folder('ctl3')
    folder('notes', lines: ['notes has no file a'])
    folder(
      'solo', word: 'solo', rows: [[:claude, 'CLAUDE.md']],
      lines: ['solo has no file CLAUDE.md']
    )
  end

  it 'refuses a bad usage' do
    expect(word('/bad', [])).to eq([1, '', "usage: fork needs a folder\n"])
  end

  it 'finds nothing' do
    expect(word('/clean', %w[clean])).to eq([0, '', ''])
  end

  it 'prints the lines of two folders in order' do
    expect(word('/two', %w[moon sun]))
      .to eq([1, "moon has no file a\nsun has no file b\n", ''])
  end

  it 'prints the hits of two folders after all the missing lines' do
    expect(word('/hits', %w[hits more]))
      .to eq([1, "hits has no file a\ndisk/x hit\ndisk/y hit\n", ''])
  end

  it 'gives 2 for a halted run with no lines' do
    expect(word('/halt', %w[halt])).to eq([2, '', ''])
  end

  it 'gives 2 and prints the lines for an unknown rule' do
    expect(word('/unknown', %w[unknown]))
      .to eq([2, "unknown has no file a\n", ''])
  end

  it 'refuses a locked path' do
    expect(word('/locked', %w[locked]))
      .to eq([2, '', "locked/CLAUDE.local.md cannot be read\n"])
  end

  it 'refuses a file that is not UTF-8' do
    expect(word('/wide', %w[wide]))
      .to eq([2, '', "wide/CLAUDE.md is not UTF-8\n"])
  end

  it 'prints locked paths before wide ones' do
    expect(word('/both', %w[both]))
      .to eq([2, '', "both/a cannot be read\nboth/b is not UTF-8\n"])
  end

  it 'escapes a control character in a line' do
    expect(word('/ctl', %w[ctl])).to eq([1, "ctl has no file a\\x07\n", ''])
  end

  it 'escapes a control character in a locked path' do
    expect(word('/ctlerr', %w[ctl2]))
      .to eq([2, '', "ctl2/a\\x07.md cannot be read\n"])
  end

  it 'escapes a control character in a usage line' do
    expect(word('/ctlusage', %w[ctl3]))
      .to eq([1, '', "usage: fork needs a\\x07\n"])
  end

  it 'prints the notes of the run' do
    expect(word('/notes', %w[notes]))
      .to eq([1, "notes has no file a\n", "note\n"])
  end

  it 'takes Pattern::Folder for a word that is not fork' do
    expect(word('/solo', %w[solo], 'solo'))
      .to eq([1, "solo has no file CLAUDE.md\n", ''])
  end

  def word(dir, folders, name = 'fork')
    capture { described_class.new(name, folders, dir, '/h').code }
  end

  def capture
    out, err = StringIO.new, StringIO.new
    $stdout, $stderr = out, err
    [yield, out.string, err.string]
  ensure
    $stdout, $stderr = STDOUT, STDERR
  end

  def double(answers)
    obj = Object.new
    answers.each { |name, value| stub(obj).__send__(name) { value } }
    obj
  end

  def usage(folders, lines = [], word = 'fork')
    obj = double(lines:)
    stub(Eli::Pattern::Usage).new(word, folders) { obj }
  end

  def run(dir, hits: [], wide: [], halted: false, unknown: false, note: nil)
    obj = double(
      patterns: [:pat], hits:, wide:, halted?: halted,
      unknown?: unknown
    )
    stub(obj).warn_notes { warn note if note }
    stub(Eli::Claude::Run).new([], dir, '/h') { obj }
  end

  def folder(name, word: 'fork', rows: [[:local, 'CLAUDE.local.{name}.md']],
    lines: [], locked: [], files: [])
    obj = double(lines:, locked:, files:)
    klass = word == 'fork' ? Eli::Fork::Folder : Eli::Pattern::Folder
    stub(klass).new(word, name, rows, '/h') { obj }
  end

  def hit(disk, label)
    text = double(to_s: "#{disk} hit")
    obj = double(file: disk)
    stub(obj).labeled(label) { text }
    obj
  end
end
