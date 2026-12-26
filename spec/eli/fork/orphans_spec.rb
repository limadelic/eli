require 'tmpdir'

RSpec.describe Eli::Fork::Orphans do
  it 'gives no line for a row whose folder has a null byte' do
    Dir.mktmpdir do |dir|
      orphans = described_class.new(dir, "sub\0/CLAUDE.local.{name}.md", [])
      expect(orphans.lines(['nova'])).to eq([])
    end
  end

  it 'gives no line for a template with a null byte' do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, 'CLAUDE.local.nova.md'), '')
      orphans = described_class.new(dir, "CLAUDE.local.{name}\0.md", [])
      expect(orphans.lines(['sol'])).to eq([])
    end
  end

  it 'gives no lock for a row whose folder has a null byte' do
    Dir.mktmpdir do |dir|
      orphans = described_class.new(dir, "sub\0/CLAUDE.local.{name}.md", [])
      expect(orphans.locked).to eq([])
    end
  end
end
