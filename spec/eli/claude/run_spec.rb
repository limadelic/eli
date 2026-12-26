require 'fileutils'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::CLI do
  include Capture

  it 'runs a CLAUDE.md in ruby' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.md'), "* one\n")
      expect(run_in(dir, ['CLAUDE.md']))
        .to eq([1, "CLAUDE.md:1 bullet * must be -\n", ''])
    end
  end

  it 'reads a CLAUDE.md from its own folder' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'moon'))
      File.write(File.join(dir, 'moon', 'CLAUDE.md'), "* one\n")
      expect(run_in(File.join(dir, 'moon'), ['CLAUDE.md']))
        .to eq([1, "CLAUDE.md:1 bullet * must be -\n", ''])
    end
  end

  it 'returns 0 for a clean CLAUDE.md' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.md'), "- one\n")
      expect(run_in(dir, ['CLAUDE.md'])).to eq([0, '', ''])
    end
  end

  it 'returns 2 and names a missing CLAUDE.md' do
    Dir.mktmpdir do |dir|
      expect(run_in(dir, ['CLAUDE.md'])).to eq([2, '', "no file CLAUDE.md\n"])
    end
  end

  it 'reads the files in path order, ignoring case' do
    Dir.mktmpdir do |dir|
      %w[Moon mars].each do |name|
        Dir.mkdir(File.join(dir, name))
        File.write(File.join(dir, name, 'CLAUDE.md'), "* one\n")
      end
      expect(run_in(dir, ['Moon/CLAUDE.md', 'mars/CLAUDE.md']))
        .to eq(
          [
            1,
            "mars/CLAUDE.md:1 bullet * must be -\n" \
            "Moon/CLAUDE.md:1 bullet * must be -\n",
            ''
          ]
        )
    end
  end

  it 'reads a file given twice with its hits sorted by line and rule' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.md'), "* a [x](mars.md)\n")
      expect(run_in(dir, ['CLAUDE.md', 'CLAUDE.md']))
        .to eq(
          [
            1,
            "CLAUDE.md:1 bullet * must be -\nCLAUDE.md:1 bullet * must be -\n" \
            "CLAUDE.md:1 link mars.md does not exist\n" \
            "CLAUDE.md:1 link mars.md does not exist\n",
            ''
          ]
        )
    end
  end

  it 'checks a skill, a CLAUDE.md and a local in a folder, by path' do
    Dir.mktmpdir do |dir|
      write_kinds(dir)
      expect(run_in(dir, ['mars']))
        .to eq(
          [
            1,
            "mars/CLAUDE.local.md:3 " \
            "local/keyed must be \"- <key>: <words>\"\n" \
            "mars/CLAUDE.md:1 bullet * must be -\n" \
            "mars/SKILL.md:2 name moon is not its folder mars\n",
            ''
          ]
        )
    end
  end

  it 'checks the skill, CLAUDE.md and local given as two words' do
    Dir.mktmpdir do |dir|
      write_kinds(dir)
      expect(run_in(dir, ['mars/SKILL.md', 'mars/CLAUDE.md']))
        .to eq(
          [
            1,
            "mars/CLAUDE.md:1 bullet * must be -\n" \
            "mars/SKILL.md:2 name moon is not its folder mars\n",
            ''
          ]
        )
    end
  end

  it 'halts a folder of three kinds on a bad .eli.yml' do
    Dir.mktmpdir do |dir|
      write_kinds(dir)
      File.write(File.join(dir, '.eli.yml'), "a: [unclosed\n")
      expect(run_in(dir, ['mars'])).to eq([2, '', ".eli.yml does not parse\n"])
    end
  end

  it 'checks an agent file given by its path with the agent name rules' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'agents'))
      File.write(
        File.join(dir, 'agents', 'mars.md'),
        "---\nname: mars:sol\ndescription: Fixture.\n---\n"
      )
      expect(run_in(dir, ['agents/mars.md']))
        .to eq([1, "agents/mars.md:2 name mars:sol has a colon\n", ''])
    end
  end

  it 'checks a SKILL.md in an agents folder with the skill name rules' do
    Dir.mktmpdir do |dir|
      Dir.mkdir(File.join(dir, 'agents'))
      File.write(
        File.join(dir, 'agents', 'SKILL.md'),
        "---\nname: pluto\ndescription: Fixture.\n---\n"
      )
      expect(run_in(dir, ['agents/SKILL.md']))
        .to eq(
          [1, "agents/SKILL.md:2 name pluto is not its folder agents\n", '']
        )
    end
  end

  it 'returns 0 for a folder of three clean kinds' do
    Dir.mktmpdir do |dir|
      mars = File.join(dir, 'mars')
      Dir.mkdir(mars)
      File.write(
        File.join(mars, 'SKILL.md'), "---\nname: mars\ndescription: x\n---\n"
      )
      File.write(File.join(mars, 'CLAUDE.md'), "- one\n")
      File.write(File.join(mars, 'CLAUDE.local.md'), "## Rules\n\n- moon: a\n")
      expect(run_in(dir, ['mars'])).to eq([0, '', ''])
    end
  end

  def put(dir, name, body)
    FileUtils.mkdir_p(dir)
    File.write(File.join(dir, name), body)
  end

  it 'checks an agent md file beside it and skips other md files' do
    Dir.mktmpdir do |dir|
      put(File.join(dir, 'agents'), 'x.md', "---\ndescription: x\n---\n")
      put(File.join(dir, 'notes'), 'x.md', '')
      Dir.chdir(dir) do
        files = Eli::Claude::Files.new(%w[.]).list
        expect { expect(Eli::Claude::Run.new(files, dir, dir).code).to eq(1) }
          .to output("agents/x.md:1 name missing\n").to_stdout
      end
    end
  end

  it 'skips a folder named like an md file in an agents folder' do
    Dir.mktmpdir do |dir|
      agents = File.join(dir, 'agents')
      put(agents, 'mars.md', "---\nname: mars\ndescription: x\n---\n")
      put(File.join(agents, 'pluto.md'), 'notes.txt', '')
      Dir.chdir(dir) do
        files = Eli::Claude::Files.new(%w[agents]).list
        expect { expect(Eli::Claude::Run.new(files, dir, dir).code).to eq(0) }
          .to output('').to_stdout
      end
    end
  end

  it 'checks the skills of an agent from its own folder' do
    Dir.mktmpdir do |root|
      agents = File.join(root, 'moon', '.claude', 'agents')
      body = "---\nname: mars\ndescription: x\nskills:\n  - pluto\n---\n"
      put(agents, 'mars.md', body)
      Dir.chdir(agents) do
        run = Eli::Claude::Run.new(%w[mars.md], agents, root)
        expect { expect(run.code).to eq(1) }
          .to output("mars.md:5 skills pluto does not exist\n").to_stdout
      end
    end
  end

  it 'does not check the skills of a skill' do
    Dir.mktmpdir do |root|
      body = "---\nname: moon\ndescription: x\nskills:\n  - pluto\n---\n"
      put(File.join(root, 'moon'), 'SKILL.md', body)
      Dir.chdir(root) do
        run = Eli::Claude::Run.new(%w[moon/SKILL.md], root, root)
        expect { expect(run.code).to eq(0) }.to output('').to_stdout
      end
    end
  end

  it 'checks a SKILL.md in an agents folder as a skill' do
    Dir.mktmpdir do |root|
      agents = File.join(root, 'moon', '.claude', 'agents')
      body = "---\nname: agents\ndescription: x\nskills:\n  - pluto\n---\n"
      put(agents, 'SKILL.md', body)
      Dir.chdir(agents) do
        run = Eli::Claude::Run.new(%w[SKILL.md], agents, root)
        expect { expect(run.code).to eq(0) }.to output('').to_stdout
      end
    end
  end

  it 'shows a null byte in a link target as \0' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.md'), "- [a](a\0b.md)\n")
      expect(run_in(dir, ['CLAUDE.md']))
        .to eq([1, "CLAUDE.md:1 link a\\0b.md does not exist\n", ''])
    end
  end

  it 'lints a skill at any path as a skill by its slot' do
    Dir.mktmpdir('mars') do |dir|
      path = File.join(dir, 'notes.md')
      File.write(path, "---\nname: #{File.basename(dir)}\n---\n")
      found = Eli::Claude::Run.new([], dir, dir).hits([[:skill, path]])
      expect(found.map(&:to_s)).to eq(["#{path}:1 description missing"])
    end
  end

  def write_kinds(dir)
    mars = File.join(dir, 'mars')
    Dir.mkdir(mars)
    File.write(
      File.join(mars, 'SKILL.md'), "---\nname: moon\ndescription: x\n---\n"
    )
    File.write(File.join(mars, 'CLAUDE.md'), "* one\n")
    File.write(
      File.join(mars, 'CLAUDE.local.md'), "## Rules\n\n- main lane here\n"
    )
  end
end
