require 'tmpdir'

RSpec.describe Eli::Local::Checks::Plans do
  def hits(text)
    Eli::Local::Scan.new(text, file: 'CLAUDE.local.kent.md').hits.map(&:text)
  end

  it 'keeps the slash of a path that names a folder' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/kent')
        File.write('plans/kent/ok.md', '')

        expect(hits("## Riley\n## Plans\n- d: plans/kent/\n")).to eq(['d has no file plans/kent/'])
      end
    end
  end

  it 'keeps the slash of a path to a file' do
    Dir.mktmpdir do |dir|
      Dir.chdir(dir) do
        Dir.mkdir('plans')
        Dir.mkdir('plans/kent')
        File.write('plans/kent/ok.md', '')

        expect(hits("## Riley\n## Plans\n- a: plans/kent/ok.md/\n")).to eq(['a has no file plans/kent/ok.md/'])
      end
    end
  end
end
