require 'stringio'
require 'tmpdir'

RSpec.describe Eli::Rulebook do
  let(:out) { StringIO.new }

  def run(*argv)
    described_class.new(argv, out:).code
  end

  it 'prints the core rules and returns 0' do
    expect(run('core')).to eq(0)
    expect(out.string.lines.size).to eq(13)
  end

  it 'prints the fork rules and returns 0' do
    expect(run('fork')).to eq(0)
    expect(out.string.lines.size).to eq(13)
  end

  it 'prints the local rules with the role line' do
    expect(run('local')).to eq(0)
    expect(out.string)
      .to include('- Only an idol or core local has a role line')
  end

  it 'prints the whole local list line for line' do
    expect(run('local')).to eq(0)
    expect(out.string).to eq(<<~TEXT)
      - Each ruling is one line: "- <key>: <clean words>".
      - A key is 1 to 3 words.
      - A row in Todo or Plans or Cards or Rules has 200 characters or fewer.
      - A ruling has no date.
      - A ruling does not say "the human".
      - A ruling has no swearing.
      - A key is used one time in its section. A new ruling with the same key replaces the old line.
      - Todo has 10 rows or fewer. Plans has 10 rows or fewer. Cards has 10 rows or fewer. Rules has 50 rows or fewer.
      - A core starts with "## Locals" when it has forks. Then "## Riley", "## Todo" and "## Rules", in that order.
      - A fork starts with "## Riley". Then "## Todo" and "## Rules", in that order.
      - Each section is used one time.
      - Each "## Locals" row is "- <fork name>: <absolute path to an .md>".
      - Only an idol or core local has a role line, and it must have one (eli local role).
      - An idol or core local has a gig line, a solo may, a fork never (eli local gig needs one).
    TEXT
  end

  it 'prints the local rules past a broken config' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, '.eli.yml'), 'a: [unclosed')
      Dir.chdir(dir) { expect(run('local')).to eq(0) }
    end
    expect(out.string.lines.size).to eq(14)
  end

  it 'ignores the words after the list name' do
    expect(run('core', 'mars', 'moon')).to eq(0)
    expect(out.string.lines.size).to eq(13)
  end

  it 'prints nothing with no list name' do
    expect(run).to eq(0)
    expect(out.string).to be_empty
  end

  it 'raises an unknown list name' do
    expect { run('moon') }
      .to raise_error(
        Eli::Error, 'unknown rules list moon, use core, fork or local'
      )
    expect(out.string).to be_empty
  end
end
