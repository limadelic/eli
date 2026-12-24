require 'fileutils'
require 'tmpdir'

RSpec.describe Eli::Global do
  let(:home) { Dir.mktmpdir }
  let(:file) { File.join(home, '.claude', 'CLAUDE.md') }

  after { FileUtils.remove_entry(home) }

  def write(text)
    FileUtils.mkdir_p(File.dirname(file))
    File.write(file, text)
  end

  it 'gives no lines when the global CLAUDE.md is clean' do
    write("# Home\n")

    expect(described_class.check(home)).to eq([])
  end

  it 'gives the size line when the global CLAUDE.md is over 200 lines' do
    write("x\n" * 201)

    expect(described_class.check(home))
      .to eq(['~/.claude/CLAUDE.md:201 size 201 > 200'])
  end

  it 'raises when there is no global CLAUDE.md' do
    expect { described_class.check(home) }
      .to raise_error(Eli::Error, 'no ~/.claude/CLAUDE.md')
  end
end
