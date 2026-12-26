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
          "mars/CLAUDE.md:1 bullet * must be -\n" \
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

  it 'halts on a config key written two times' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), "sections: 2\nsections: 3\n")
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

  it 'reports a skill name written two times as a broken frontmatter' do
    Dir.mktmpdir do |dir|
      skill(dir, 'mars', 'name: mars', 'name: mars', 'description: Fixture.')
      expect { expect(check(dir, %w[mars])).to eq(1) }
        .to output("mars/SKILL.md:1 frontmatter does not parse\n").to_stdout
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

  describe 'the default limits' do
    include Capture

    def lint_body(body)
      Dir.mktmpdir do |dir|
        skill(dir, 'mars', 'name: mars', 'description: Fixture.')
        File.write(
          File.join(dir, 'mars', 'SKILL.md'),
          "---\nname: mars\ndescription: Fixture.\n---\n#{body}"
        )
        run_in(dir, %w[mars])
      end
    end

    it 'gives no fault for 7 sections' do
      expect(lint_body("## a\n" * 7)).to eq([0, '', ''])
    end

    it 'gives no fault for 7 steps' do
      expect(lint_body("## a\n" + "One.\n\n" * 7)).to eq([0, '', ''])
    end

    it 'reports 8 steps past the limit of 7' do
      expect(lint_body("## a\n" + "One.\n\n" * 8))
        .to eq(
          [1, "mars/SKILL.md:20 steps 8 > 7, cut 1 or split the section\n", '']
        )
    end

    it 'gives no fault for a step of 255 characters' do
      expect(lint_body("## a\n#{'a' * 255}\n")).to eq([0, '', ''])
    end

    it 'reports a step of 256 characters' do
      expect(lint_body("## a\n#{'a' * 256}\n"))
        .to eq([1, "mars/SKILL.md:6 step 256 > 255, cut 1\n", ''])
    end

    it 'gives no fault for a dash bullet' do
      expect(lint_body("## a\n- one\n")).to eq([0, '', ''])
    end

    it 'reports a star bullet with the dash limit' do
      expect(lint_body("## a\n* one\n"))
        .to eq([1, "mars/SKILL.md:6 bullet * must be -\n", ''])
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

RSpec.describe Eli::Claude::Skills do
  def write(dir, name, body = '')
    path = File.join(dir, name, 'SKILL.md')
    FileUtils.mkdir_p(File.dirname(path))
    File.write(path, "---\nname: #{name}\ndescription: Fixture.\n---\n#{body}")
    path
  end

  it 'makes the skill template one time for files with one config' do
    Dir.mktmpdir do |dir|
      mars = write(dir, 'mars')
      moon = write(dir, 'moon')
      skills = described_class.new(Eli::Settings::Stack.new(dir, dir), dir)
      allow(Eli::Template).to receive(:new).and_call_original
      skills.hits(mars)
      skills.hits(moon)
      expect(Eli::Template)
        .to have_received(:new).with('skill', Eli::Agent::Shape, {}).once
    end
  end

  it 'gives each config its own limits' do
    Dir.mktmpdir do |dir|
      mars = write(dir, 'mars', "## a\n## b\n## c\n")
      moon = write(dir, 'moon', "## a\n## b\n## c\n")
      stack = Eli::Settings::Stack.new(dir, dir)
      allow(stack).to receive(:merged).and_return({ 'sections' => 2 }, {})
      skills = described_class.new(stack, dir)
      expect(skills.hits(mars).map(&:to_s)).to eq(["#{mars}:7 sections 3 > 2"])
      expect(skills.hits(moon)).to eq([])
    end
  end
end
