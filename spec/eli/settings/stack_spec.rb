require 'fileutils'
require 'tmpdir'
require 'timeout'
require_relative '../../spec_helper'

RSpec.describe Eli::Settings::Stack do
  def with_tree
    Dir.mktmpdir do |root|
      home, cwd = %w[home cwd/sub].map { |name| File.join(root, name) }
      FileUtils.mkdir_p([cwd, File.join(home, '.claude', 'skills')])
      yield root, home, cwd
    end
  end

  def notes_of(text)
    with_tree do |_root, home, cwd|
      File.write(File.join(cwd, '.eli.yml'), text)
      described_class.new(cwd, home).notes
    end
  end

  it 'has no notes without a config' do
    with_tree do |_root, home, cwd|
      stack = described_class.new(cwd, home)
      expect([stack.notes, stack.halted?, stack.unknown?])
        .to eq([[], false, false])
    end
  end

  it 'names an unknown key in the parent layer' do
    with_tree do |root, home, cwd|
      File.write(File.join(root, 'cwd', '.eli.yml'), "foo: 1\n")
      expect(described_class.new(cwd, home).notes)
        .to eq(["#{File.join(root, 'cwd', '.eli.yml')} unknown rule foo"])
    end
  end

  it 'names a constructor key as an unknown rule' do
    with_tree do |_root, home, cwd|
      File.write(File.join(cwd, '.eli.yml'), "constructor: 1\n")
      expect(described_class.new(cwd, home).notes)
        .to eq(['.eli.yml unknown rule constructor'])
    end
  end

  it 'halts on an invalid value and gives its json' do
    with_tree do |_root, home, cwd|
      File.write(File.join(cwd, '.eli.yml'), "bullet: x\n")
      stack = described_class.new(cwd, home)
      expect([stack.halted?, stack.notes])
        .to eq([true, ['.eli.yml bullet: invalid value "x"']])
    end
  end

  it 'reads the home skills layer last' do
    with_tree do |_root, home, cwd|
      File.write(File.join(home, '.claude', 'skills', '.eli.yml'), "steps: x\n")
      expect(described_class.new(cwd, home).halted?).to be true
    end
  end

  it 'merges the layers with the nearest value winning' do
    with_tree do |root, home, cwd|
      File.write(File.join(root, '.eli.yml'), "steps: 5\nsections: 3\n")
      File.write(File.join(root, 'cwd', '.eli.yml'), "steps: 1\n")
      expect(described_class.new(cwd, home).merged)
        .to eq('steps' => 1, 'sections' => 3)
    end
  end

  it 'leaves out a layer that does not parse when it merges' do
    with_tree do |root, home, cwd|
      File.write(File.join(root, '.eli.yml'), "steps: 5\n")
      File.write(File.join(root, 'cwd', '.eli.yml'), "a: [unclosed\n")
      expect(described_class.new(cwd, home).merged).to eq('steps' => 5)
    end
  end

  it 'reads a config that two paths reach once' do
    with_tree do |root, home, cwd|
      target = File.join(root, 'cwd', '.eli.yml')
      File.write(target, "foo: 1\n")
      File.symlink(target, File.join(home, '.claude', 'skills', '.eli.yml'))
      expect(described_class.new(cwd, home).notes)
        .to eq(["#{target} unknown rule foo"])
    end
  end

  it 'lets the folder config win over the home config' do
    with_tree do |_root, home, cwd|
      home_file = File.join(home, '.claude', 'skills', '.eli.yml')
      File.write(home_file, "steps: 5\n")
      File.write(File.join(cwd, '.eli.yml'), "steps: 1\n")
      expect(described_class.new(cwd, home).merged).to eq('steps' => 1)
    end
  end

  it 'reports a number that is null' do
    expect(notes_of("step:\n")).to eq(['.eli.yml step: invalid value null'])
  end

  it 'reports a number that is a list' do
    expect(notes_of("steps: [warn, x]\n"))
      .to eq(['.eli.yml steps: invalid value ["warn","x"]'])
  end

  it 'reports a number that is a map' do
    expect(notes_of("step: {a: 1}\n"))
      .to eq(['.eli.yml step: invalid value {"a":1}'])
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
      expect(notes_of("#{text}\n")).to eq([".eli.yml #{fault}"])
    end
  end

  it 'reads a branch named no or off as text' do
    with_tree do |_root, home, cwd|
      File.write(File.join(cwd, '.eli.yml'), "branches: [no, off]\n")
      expect(described_class.new(cwd, home).merged)
        .to eq('branches' => %w[no off])
    end
  end

  it 'reports a bullet that is a number' do
    expect(notes_of("bullet: 5\n")).to eq(['.eli.yml bullet: invalid value 5'])
  end

  it 'reports a bullet that is a list' do
    expect(notes_of("bullet: [warn, x]\n"))
      .to eq(['.eli.yml bullet: invalid value ["warn","x"]'])
  end

  it 'takes a pattern name whole from the nearest layer that names it' do
    with_tree do |root, home, cwd|
      home_file = File.join(home, '.claude', 'skills', '.eli.yml')
      home_text = "patterns:\n  duo:\n    claude: CLAUDE.md\n    skill: x\n"
      cwd_text = "patterns:\n  duo:\n    claude: NOTES.md\n"
      File.write(home_file, home_text)
      File.write(File.join(root, 'cwd', '.eli.yml'), cwd_text)
      expect(described_class.new(cwd, home).patterns)
        .to eq('duo' => { 'claude' => 'NOTES.md' })
    end
  end

  it 'keeps the pattern names of every layer' do
    with_tree do |_root, home, cwd|
      home_file = File.join(home, '.claude', 'skills', '.eli.yml')
      File.write(home_file, "patterns:\n  duo:\n    claude: CLAUDE.md\n")
      trio_text = "patterns:\n  trio:\n    claude: CLAUDE.md\n"
      File.write(File.join(cwd, '.eli.yml'), trio_text)
      expect(described_class.new(cwd, home).patterns.keys)
        .to contain_exactly('duo', 'trio')
    end
  end

  it 'skips a pattern name whose entry is not a map' do
    with_tree do |_root, home, cwd|
      File.write(File.join(cwd, '.eli.yml'), "patterns:\n  duo: 5\n")
      expect(described_class.new(cwd, home).patterns).to eq({})
    end
  end

  it 'gives no patterns for a patterns block that is not a map' do
    with_tree do |_root, home, cwd|
      File.write(File.join(cwd, '.eli.yml'), "patterns: 5\n")
      expect(described_class.new(cwd, home).patterns).to eq({})
    end
  end

  it 'reports a pattern fault with its config path and halts' do
    with_tree do |_root, home, cwd|
      text = "patterns:\n  duo:\n    bogus: x\n"
      File.write(File.join(cwd, '.eli.yml'), text)
      stack = described_class.new(cwd, home)
      fault = '.eli.yml patterns: duo unknown kind "bogus", ' \
              'use agent, claude, local or skill'
      expect([stack.notes, stack.halted?]).to eq([[fault], true])
    end
  end

  it 'lists the notes by group, then by file order' do
    text = "patterns:\n  sol:\n    bogus: x\nmoon: 1\nmars: 1\n" \
           "sections: moon\nbullet: mars\n"

    expect(notes_of(text))
      .to eq(
        [
          '.eli.yml sections: invalid value "moon"',
          '.eli.yml bullet: invalid value "mars"',
          '.eli.yml unknown rule moon',
          '.eli.yml unknown rule mars',
          '.eli.yml patterns: sol unknown kind "bogus", ' \
          'use agent, claude, local or skill'
        ]
      )
  end

  it 'skips a folder named .eli.yml' do
    with_tree do |_root, home, cwd|
      FileUtils.mkdir_p(File.join(cwd, '.eli.yml'))
      expect(described_class.new(cwd, home).notes).to eq([])
    end
  end

  it 'halts on a link to nothing named .eli.yml' do
    with_tree do |_root, home, cwd|
      File.symlink(File.join(cwd, 'nowhere'), File.join(cwd, '.eli.yml'))
      stack = described_class.new(cwd, home)
      expect([stack.notes, stack.halted?])
        .to eq([['.eli.yml cannot be read'], true])
    end
  end

  it 'halts on a link to itself named .eli.yml' do
    with_tree do |_root, home, cwd|
      path = File.join(cwd, '.eli.yml')
      File.symlink(path, path)
      stack = described_class.new(cwd, home)
      expect([stack.notes, stack.halted?])
        .to eq([['.eli.yml cannot be read'], true])
    end
  end

  it 'skips a pipe named .eli.yml' do
    with_tree do |_root, home, cwd|
      File.mkfifo(File.join(cwd, '.eli.yml'))
      Timeout.timeout(2) do
        stack = described_class.new(cwd, home)
        expect([stack.notes, stack.merged]).to eq([[], {}])
      end
    end
  end
end
