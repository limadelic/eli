require 'fileutils'
require 'tmpdir'
require 'timeout'
require_relative '../../spec_helper'

RSpec.describe Eli::Settings::Stack do
  around do |example|
    Dir.mktmpdir do |root|
      Dir.chdir(File.realpath(root)) do
        FileUtils.mkdir_p(['cwd/sub', 'home/.claude/skills'])
        example.run
      end
    end
  end

  def dir = Dir.pwd

  def at(name) = File.join(dir, name)

  def cwd = at('cwd/sub')

  def home = at('home')

  def put(name, text) = File.write(name, text)

  def make(folder, base) = described_class.new(folder, base)

  def note(text) = ".eli.yml #{text}"

  def notes_for(*texts) = texts.map { |text| note(text) }

  def path_note(name, text) = "#{at(name)} #{text}"

  def kind_note(name)
    note(
      "patterns: #{name} unknown kind \"bogus\", " \
      'use agent, claude, local or skill'
    )
  end

  def skills(text) = put('home/.claude/skills/.eli.yml', text)

  it 'has no notes without a config' do
    stack = make(cwd, home)
    expect([stack.notes, stack.halted?, stack.unknown?])
      .to eq([[], false, false])
  end

  it 'names an unknown key in the parent layer' do
    put('cwd/.eli.yml', "foo: 1\n")
    expect(make(cwd, home).notes)
      .to eq([path_note('cwd/.eli.yml', 'unknown rule foo')])
  end

  it 'names a constructor key as an unknown rule' do
    put('cwd/sub/.eli.yml', "constructor: 1\n")
    expect(make(cwd, home).notes).to eq([note('unknown rule constructor')])
  end

  it 'halts on an invalid value and gives its json' do
    put('cwd/sub/.eli.yml', "bullet: x\n")
    stack = make(cwd, home)
    expect([stack.halted?, stack.notes])
      .to eq([true, [note('bullet: invalid value "x"')]])
  end

  it 'raises the note of an invalid value on check' do
    put('cwd/sub/.eli.yml', "sections: off\n")
    expect { make(cwd, home).check }
      .to raise_error(Eli::Error, note('sections: invalid value "off"'))
  end

  it 'raises the note of a file that does not parse on check' do
    put('cwd/sub/.eli.yml', "a: [\n")
    expect { make(cwd, home).check }
      .to raise_error(Eli::Error, note('does not parse'))
  end

  it 'names an invalid value in a parent folder by its full path' do
    put('cwd/.eli.yml', "sections: off\n")
    expect(make(cwd, home).notes)
      .to eq([path_note('cwd/.eli.yml', 'sections: invalid value "off"')])
  end

  it 'reads the home skills layer last' do
    put('home/.claude/skills/.eli.yml', "steps: x\n")
    expect(make(cwd, home).halted?).to be true
  end

  it 'merges the layers with the nearest value winning' do
    put('.eli.yml', "steps: 5\nsections: 3\n")
    put('cwd/.eli.yml', "steps: 1\n")
    expect(make(cwd, home).merged).to eq('steps' => 1, 'sections' => 3)
  end

  it 'leaves out a layer that does not parse when it merges' do
    put('.eli.yml', "steps: 5\n")
    put('cwd/.eli.yml', "a: [unclosed\n")
    expect(make(cwd, home).merged).to eq('steps' => 5)
  end

  it 'reads a config that two paths reach once' do
    put('cwd/.eli.yml', "foo: 1\n")
    File.symlink(at('cwd/.eli.yml'), 'home/.claude/skills/.eli.yml')
    expect(make(cwd, home).notes)
      .to eq([path_note('cwd/.eli.yml', 'unknown rule foo')])
  end

  it 'lets the folder config win over the home config' do
    put('home/.claude/skills/.eli.yml', "steps: 5\n")
    put('cwd/sub/.eli.yml', "steps: 1\n")
    expect(make(cwd, home).merged).to eq('steps' => 1)
  end

  it 'reports a number that is null' do
    put('cwd/sub/.eli.yml', "step:\n")
    expect(make(cwd, home).notes).to eq([note('step: invalid value null')])
  end

  it 'reports a number that is a list' do
    put('cwd/sub/.eli.yml', "steps: [warn, x]\n")
    expect(make(cwd, home).notes)
      .to eq([note('steps: invalid value ["warn","x"]')])
  end

  it 'reports a number that is a map' do
    put('cwd/sub/.eli.yml', "step: {a: 1}\n")
    expect(make(cwd, home).notes).to eq([note('step: invalid value {"a":1}')])
  end

  {
    'sections: off' => 'sections: invalid value "off"',
    'sections: no' => 'sections: invalid value "no"',
    'sections: yes' => 'sections: invalid value "yes"',
    'sections: on' => 'sections: invalid value "on"',
    'sections: false' => 'sections: invalid value false',
    'sections: true' => 'sections: invalid value true',
    'sections:' => 'sections: invalid value null',
    'sections: "7"' => 'sections: invalid value "7"',
    'sections: 7.5' => 'sections: invalid value 7.5',
    'step: 2024-01-01' => 'step: invalid value "2024-01-01"'
  }.each do |text, fault|
    it "reports #{fault} as written" do
      put('cwd/sub/.eli.yml', "#{text}\n")
      expect(make(cwd, home).notes).to eq([note(fault)])
    end
  end

  it 'reads a branch named no or off as text' do
    put('cwd/sub/.eli.yml', "branches: [no, off]\n")
    expect(make(cwd, home).merged).to eq('branches' => %w[no off])
  end

  it 'reports a bullet that is a number' do
    put('cwd/sub/.eli.yml', "bullet: 5\n")
    expect(make(cwd, home).notes).to eq([note('bullet: invalid value 5')])
  end

  it 'reports a bullet that is a list' do
    put('cwd/sub/.eli.yml', "bullet: [warn, x]\n")
    expect(make(cwd, home).notes)
      .to eq([note('bullet: invalid value ["warn","x"]')])
  end

  it 'takes a pattern name whole from the nearest layer that names it' do
    skills("patterns:\n  duo:\n    claude: CLAUDE.md\n    skill: x\n")
    put('cwd/.eli.yml', "patterns:\n  duo:\n    claude: NOTES.md\n")
    expect(make(cwd, home).patterns).to eq('duo' => { 'claude' => 'NOTES.md' })
  end

  it 'keeps the pattern names of every layer' do
    skills("patterns:\n  duo:\n    claude: CLAUDE.md\n")
    put('cwd/sub/.eli.yml', "patterns:\n  trio:\n    claude: CLAUDE.md\n")
    expect(make(cwd, home).patterns.keys).to contain_exactly('duo', 'trio')
  end

  it 'skips a pattern name whose entry is not a map' do
    put('cwd/sub/.eli.yml', "patterns:\n  duo: 5\n")
    expect(make(cwd, home).patterns).to eq({})
  end

  it 'gives no patterns for a patterns block that is not a map' do
    put('cwd/sub/.eli.yml', "patterns: 5\n")
    expect(make(cwd, home).patterns).to eq({})
  end

  it 'reports a pattern fault with its config path and halts' do
    put('cwd/sub/.eli.yml', "patterns:\n  duo:\n    bogus: x\n")
    stack = make(cwd, home)
    expect([stack.notes, stack.halted?]).to eq([[kind_note('duo')], true])
  end

  it 'reports a solo local pattern that lacks a name and halts' do
    put('cwd/sub/.eli.yml', "patterns:\n  solo:\n    local: CLAUDE.local.md\n")
    expect(make(cwd, home).notes)
      .to eq([note('patterns: solo.local must have {name} one time')])
    expect(make(cwd, home).halted?).to be true
  end

  it 'lists the value faults, then the unknown rules, in file order' do
    put('cwd/sub/.eli.yml', "moon: 1\nsections: moon\nbullet: mars\nmars: 1\n")
    values = ['sections: invalid value "moon"', 'bullet: invalid value "mars"']
    rules = ['unknown rule moon', 'unknown rule mars']
    expect(make(cwd, home).notes).to eq(notes_for(*values, *rules))
  end

  it 'lists the unknown rules in file order' do
    put('cwd/sub/.eli.yml', "moon: 1\nmars: 1\n")
    expect(make(cwd, home).notes)
      .to eq(notes_for('unknown rule moon', 'unknown rule mars'))
  end

  it 'lists the pattern fault after the unknown rules' do
    put('cwd/sub/.eli.yml', "patterns:\n  sol:\n    bogus: x\nmoon: 1\n")
    expect(make(cwd, home).notes)
      .to eq([note('unknown rule moon'), kind_note('sol')])
  end

  it 'skips a folder named .eli.yml' do
    Dir.mkdir('cwd/sub/.eli.yml')
    expect(make(cwd, home).notes).to eq([])
  end

  it 'halts on a link to nothing named .eli.yml' do
    File.symlink(at('cwd/sub/nowhere'), 'cwd/sub/.eli.yml')
    stack = make(cwd, home)
    expect([stack.notes, stack.halted?])
      .to eq([[note('cannot be read')], true])
  end

  it 'halts on a link to itself named .eli.yml' do
    File.symlink(at('cwd/sub/.eli.yml'), 'cwd/sub/.eli.yml')
    stack = make(cwd, home)
    expect([stack.notes, stack.halted?])
      .to eq([[note('cannot be read')], true])
  end

  it 'skips a pipe named .eli.yml' do
    File.mkfifo('cwd/sub/.eli.yml')
    Timeout.timeout(2) do
      stack = make(cwd, home)
      expect([stack.notes, stack.merged]).to eq([[], {}])
    end
  end

  {
    "branches: [sol]\n" => 'branches',
    "global:\n  lines: 1\n" => 'global',
    "patterns:\n  duo:\n    claude: CLAUDE.md\n" => 'patterns'
  }.each do |text, key|
    it "gives no note and is not halted for a valid #{key}" do
      put('cwd/sub/.eli.yml', text)
      expect(make(cwd, home).notes).to eq([])
      expect(make(cwd, home).halted?).to be false
    end
  end
end
