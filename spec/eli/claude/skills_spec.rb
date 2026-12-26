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

  def skill(name, body = '')
    text = "---\nname: #{name}\ndescription: Fixture.\n---\n#{body}"
    put("#{name}/SKILL.md", text)
  end

  def nameless(name)
    put("#{name}/SKILL.md", "---\ndescription: Fixture.\n---\n")
  end

  def row(file, line, text) = "#{file}:#{line} #{text}\n"

  def miss(name) = row("#{name}/SKILL.md", 1, 'name missing')

  it 'prints the faults of all files by path and exits 1' do
    put('pluto/SKILL.md', "---\nname: [pluto\ndescription: Fixture.\n---\n")
    nameless('mars')
    faults = miss('mars') +
      row('pluto/SKILL.md', 1, 'frontmatter does not parse')
    expect(run(%w[pluto mars])).to eq([1, faults, ''])
  end

  it 'prints the frontmatter fault of a broken file' do
    put('mars/SKILL.md', "---\nname: [mars\ndescription: Fixture.\n---\n")
    expect(run(%w[mars]))
      .to eq([1, row('mars/SKILL.md', 1, 'frontmatter does not parse'), ''])
  end

  it 'prints the frontmatter fault of an alias' do
    put('pluto/SKILL.md', "---\nname: *mars\ndescription: Fixture.\n---\n")
    expect(run(%w[pluto]))
      .to eq([1, row('pluto/SKILL.md', 1, 'frontmatter does not parse'), ''])
  end

  it 'prints the name fault of a skill without a name' do
    nameless('moon')
    expect(run(%w[moon])).to eq([1, miss('moon'), ''])
  end

  it 'prints the faults sorted by path' do
    %w[pluto moon mars].each { |name| nameless(name) }
    rows = %w[mars moon pluto].map { |name| miss(name) }.join
    expect(run(%w[pluto moon mars])).to eq([1, rows, ''])
  end

  it 'walks a folder and prints its faults' do
    nameless('mars/sub')
    put('mars/CLAUDE.md', "* one\n")
    faults = row('mars/CLAUDE.md', 1, 'bullet * must be -') + miss('mars/sub')
    expect(run(%w[mars])).to eq([1, faults, ''])
  end

  it 'reports a link to a file that is not there in a skill' do
    skill('mars', "See [a](pluto.md).\n")
    expect(run(%w[mars]))
      .to eq([1, row('mars/SKILL.md', 5, 'link pluto.md does not exist'), ''])
  end

  it 'returns 0 for a skill whose link is there' do
    put('mars/notes.md', '')
    skill('mars', "See [a](notes.md).\n")
    expect(run(%w[mars])).to eq([0, '', ''])
  end

  it 'reports a skill with more sections than the limit' do
    skill('mars', "## a\n" * 8)
    expect(run(%w[mars]))
      .to eq([1, row('mars/SKILL.md', 12, 'sections 8 > 7'), ''])
  end

  it 'takes the section limit from the config over the template' do
    put('.eli.yml', "sections: 2\n")
    skill('mars', "## a\n" * 3)
    expect(run(%w[mars]))
      .to eq([1, row('mars/SKILL.md', 7, 'sections 3 > 2'), ''])
  end

  it 'takes a whole float limit as its number' do
    put('.eli.yml', "sections: 2.0\n")
    skill('mars', "## a\n" * 3)
    expect(run(%w[mars]))
      .to eq([1, row('mars/SKILL.md', 7, 'sections 3 > 2'), ''])
  end

  it 'keeps the template limit for a key the config does not set' do
    put('.eli.yml', "steps: 1\n")
    skill('mars', "## a\n" * 8)
    out = row('mars/SKILL.md', 12, 'sections 8 > 7')
    expect(run(%w[mars])).to eq([1, out, ''])
  end

  it 'halts on a limit that is not a whole number' do
    put('.eli.yml', "steps: 2.5\n")
    skill('mars', "## a\n" * 8)
    expect(run(%w[mars])).to eq([2, '', ".eli.yml steps: invalid value 2.5\n"])
  end

  it 'halts on a negative limit' do
    put('.eli.yml', "steps: -1\n")
    skill('mars', "## a\n" * 8)
    expect(run(%w[mars])).to eq([2, '', ".eli.yml steps: invalid value -1\n"])
  end

  it 'takes 0 as a limit' do
    put('.eli.yml', "sections: 0\n")
    skill('mars', "## a\n")
    out = row('mars/SKILL.md', 5, 'sections 1 > 0')
    expect(run(%w[mars])).to eq([1, out, ''])
  end

  it 'halts on a config that does not parse and lints nothing' do
    put('.eli.yml', "a: [unclosed\n")
    skill('mars', "## a\n" * 8)
    expect(run(%w[mars])).to eq([2, '', ".eli.yml does not parse\n"])
  end

  it 'halts on a config key written two times' do
    put('.eli.yml', "sections: 2\nsections: 3\n")
    skill('mars', "## a\n" * 8)
    expect(run(%w[mars])).to eq([2, '', ".eli.yml does not parse\n"])
  end

  it 'reports a skill name written two times as a broken frontmatter' do
    text = "---\nname: mars\nname: mars\ndescription: Fixture.\n---\n"
    put('mars/SKILL.md', text)
    expect(run(%w[mars]))
      .to eq([1, row('mars/SKILL.md', 1, 'frontmatter does not parse'), ''])
  end

  it 'halts on a bad value, prints it and lints nothing' do
    put('.eli.yml', "sections: of\n")
    skill('mars', "## a\n" * 8)
    expect(run(%w[mars]))
      .to eq([2, '', %(.eli.yml sections: invalid value "of"\n)])
  end

  it 'lints a skill and exits 2 for an unknown key' do
    put('.eli.yml', "width: 80\n")
    skill('mars', "## a\n" * 8)
    out = row('mars/SKILL.md', 12, 'sections 8 > 7')
    expect(run(%w[mars])).to eq([2, out, ".eli.yml unknown rule width\n"])
  end

  describe 'the default limits' do
    it 'gives no fault for 7 sections' do
      skill('mars', "## a\n" * 7)
      expect(run(%w[mars])).to eq([0, '', ''])
    end

    it 'gives no fault for 7 steps' do
      skill('mars', "## a\n" + "One.\n\n" * 7)
      expect(run(%w[mars])).to eq([0, '', ''])
    end

    it 'reports 8 steps past the limit of 7' do
      skill('mars', "## a\n" + "One.\n\n" * 8)
      out = row('mars/SKILL.md', 20, 'steps 8 > 7, cut 1 or split the section')
      expect(run(%w[mars])).to eq([1, out, ''])
    end

    it 'gives no fault for a step of 255 characters' do
      skill('mars', "## a\n#{'a' * 255}\n")
      expect(run(%w[mars])).to eq([0, '', ''])
    end

    it 'reports a step of 256 characters' do
      skill('mars', "## a\n#{'a' * 256}\n")
      out = row('mars/SKILL.md', 6, 'step 256 > 255, cut 1')
      expect(run(%w[mars])).to eq([1, out, ''])
    end

    it 'gives no fault for a dash bullet' do
      skill('mars', "## a\n- one\n")
      expect(run(%w[mars])).to eq([0, '', ''])
    end

    it 'reports a star bullet with the dash limit' do
      skill('mars', "## a\n* one\n")
      out = row('mars/SKILL.md', 6, 'bullet * must be -')
      expect(run(%w[mars])).to eq([1, out, ''])
    end
  end

  it 'returns 0 for a clean skill' do
    skill('moon')
    expect(run(%w[moon])).to eq([0, '', ''])
  end
end
