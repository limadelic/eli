require 'fileutils'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::CLI do
  def skill(dir, name, *lines)
    path = File.join(dir, name, 'SKILL.md')
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, "---\n#{lines.join("\n")}\n---\n")
  end

  def check(dir, args)
    Dir.chdir(dir) { described_class.new(args).run }
  end

  it 'prints each fault sorted by path and checks past a broken file' do
    Dir.mktmpdir do |dir|
      skill(dir, 'mars', 'name: [mars', 'description: Fixture.')
      skill(dir, 'moon', 'description: Fixture.')
      skill(dir, 'pluto', 'name: *mars', 'description: Fixture.')
      expect { expect(check(dir, %w[pluto moon mars])).to eq(1) }
        .to output(
          "mars/SKILL.md:1 frontmatter does not parse\n" \
          "moon/SKILL.md:1 name missing\n" \
          "pluto/SKILL.md:1 frontmatter does not parse\n"
        ).to_stdout
    end
  end

  it 'walks a folder for every kind of file it checks' do
    Dir.mktmpdir do |dir|
      skill(dir, 'mars/sub', 'description: Fixture.')
      File.write(File.join(dir, 'mars', 'CLAUDE.md'), "* one\n")
      expect { expect(check(dir, %w[mars])).to eq(1) }
        .to output(
          "mars/CLAUDE.md:1 bullet * > -\n" \
          "mars/sub/SKILL.md:1 name missing\n"
        ).to_stdout
    end
  end

  it 'reports a link to a file that is not there in a skill' do
    Dir.mktmpdir do |dir|
      skill(dir, 'mars', 'name: mars', 'description: Fixture.')
      File.write(
        File.join(dir, 'mars', 'SKILL.md'),
        "---\nname: mars\ndescription: Fixture.\n---\nSee [a](pluto.md).\n"
      )
      expect { expect(check(dir, %w[mars])).to eq(1) }
        .to output("mars/SKILL.md:5 link pluto.md does not exist\n").to_stdout
    end
  end

  it 'returns 0 for a skill whose link is there' do
    Dir.mktmpdir do |dir|
      skill(dir, 'mars', 'name: mars', 'description: Fixture.')
      File.write(File.join(dir, 'mars', 'notes.md'), '')
      File.write(
        File.join(dir, 'mars', 'SKILL.md'),
        "---\nname: mars\ndescription: Fixture.\n---\nSee [a](notes.md).\n"
      )
      expect { expect(check(dir, %w[mars])).to eq(0) }
        .to output('').to_stdout
    end
  end

  it 'reports a skill with more sections than the limit' do
    Dir.mktmpdir do |dir|
      skill(dir, 'mars', 'name: mars', 'description: Fixture.')
      File.write(
        File.join(dir, 'mars', 'SKILL.md'),
        "---\nname: mars\ndescription: Fixture.\n---\n" + "## a\n" * 8
      )
      expect { expect(check(dir, %w[mars])).to eq(1) }
        .to output("mars/SKILL.md:12 sections 8 > 7\n").to_stdout
    end
  end

  it 'takes the section limit from the config over the template' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "sections: 2\n")
      skill(dir, 'mars', 'name: mars', 'description: Fixture.')
      File.write(
        File.join(dir, 'mars', 'SKILL.md'),
        "---\nname: mars\ndescription: Fixture.\n---\n" + "## a\n" * 3
      )
      expect { expect(check(dir, %w[mars])).to eq(1) }
        .to output("mars/SKILL.md:7 sections 3 > 2\n").to_stdout
    end
  end

  it 'takes a whole float limit as its number' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "sections: 2.0\n")
      skill(dir, 'mars', 'name: mars', 'description: Fixture.')
      File.write(
        File.join(dir, 'mars', 'SKILL.md'),
        "---\nname: mars\ndescription: Fixture.\n---\n" + "## a\n" * 3
      )
      expect { expect(check(dir, %w[mars])).to eq(1) }
        .to output("mars/SKILL.md:7 sections 3 > 2\n").to_stdout
    end
  end

  it 'keeps the template limit for a key the config does not set' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "steps: 1\n")
      skill(dir, 'mars', 'name: mars', 'description: Fixture.')
      File.write(
        File.join(dir, 'mars', 'SKILL.md'),
        "---\nname: mars\ndescription: Fixture.\n---\n" + "## a\n" * 8
      )
      expect { expect(check(dir, %w[mars])).to eq(1) }
        .to output("mars/SKILL.md:12 sections 8 > 7\n").to_stdout
    end
  end

  it 'halts on a limit that is not a whole number' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "steps: 2.5\n")
      skill(dir, 'mars', 'name: mars', 'description: Fixture.')
      File.write(
        File.join(dir, 'mars', 'SKILL.md'),
        "---\nname: mars\ndescription: Fixture.\n---\n" + "## a\n" * 8
      )
      expect { expect(check(dir, %w[mars])).to eq(2) }
        .to output(".eli.yml steps: invalid value 2.5\n").to_stderr
        .and output('').to_stdout
    end
  end

  it 'halts on a negative limit' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "steps: -1\n")
      skill(dir, 'mars', 'name: mars', 'description: Fixture.')
      File.write(
        File.join(dir, 'mars', 'SKILL.md'),
        "---\nname: mars\ndescription: Fixture.\n---\n" + "## a\n" * 8
      )
      expect { expect(check(dir, %w[mars])).to eq(2) }
        .to output(".eli.yml steps: invalid value -1\n").to_stderr
        .and output('').to_stdout
    end
  end

  it 'takes 0 as a limit' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "sections: 0\n")
      skill(dir, 'mars', 'name: mars', 'description: Fixture.')
      File.write(
        File.join(dir, 'mars', 'SKILL.md'),
        "---\nname: mars\ndescription: Fixture.\n---\n## a\n"
      )
      expect { expect(check(dir, %w[mars])).to eq(1) }
        .to output("mars/SKILL.md:5 sections 1 > 0\n").to_stdout
    end
  end

  it 'halts on a config that does not parse and lints nothing' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "a: [unclosed\n")
      skill(dir, 'mars', 'name: mars', 'description: Fixture.')
      File.write(
        File.join(dir, 'mars', 'SKILL.md'),
        "---\nname: mars\ndescription: Fixture.\n---\n" + "## a\n" * 8
      )
      expect { expect(check(dir, %w[mars])).to eq(2) }
        .to output(".eli.yml does not parse\n").to_stderr
        .and output('').to_stdout
    end
  end

  it 'halts on a bad value, prints it and lints nothing' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "sections: of\n")
      skill(dir, 'mars', 'name: mars', 'description: Fixture.')
      File.write(
        File.join(dir, 'mars', 'SKILL.md'),
        "---\nname: mars\ndescription: Fixture.\n---\n" + "## a\n" * 8
      )
      expect { expect(check(dir, %w[mars])).to eq(2) }
        .to output(%(.eli.yml sections: invalid value "of"\n)).to_stderr
        .and output('').to_stdout
    end
  end

  it 'lints a skill and exits 2 for an unknown key' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "width: 80\n")
      skill(dir, 'mars', 'name: mars', 'description: Fixture.')
      File.write(
        File.join(dir, 'mars', 'SKILL.md'),
        "---\nname: mars\ndescription: Fixture.\n---\n" + "## a\n" * 8
      )
      expect { expect(check(dir, %w[mars])).to eq(2) }
        .to output("mars/SKILL.md:12 sections 8 > 7\n").to_stdout
        .and output(".eli.yml unknown rule width\n").to_stderr
    end
  end

  it 'returns 0 for a clean skill' do
    Dir.mktmpdir do |dir|
      skill(dir, 'moon', 'name: moon', 'description: Fixture.')
      expect { expect(check(dir, %w[moon])).to eq(0) }
        .to output('').to_stdout
    end
  end
end
