require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Fork::Index do
  def index_of(text)
    Dir.mktmpdir do |dir|
      file = File.join(dir, 'CLAUDE.local.md')
      File.write(file, text)
      described_class.new(file).pairs
    end
  end

  it 'reads the rows under the locals section only' do
    text = "## Locals\n- nova: /a/nova.md\n\n## Rules\n- moon: /b.md\n"
    expect(index_of(text)).to eq([%w[nova /a/nova.md]])
  end

  it 'gives no names for an index with no locals section' do
    expect(index_of("# Top\n## Rules\n- moon: /b.md\n")).to eq([])
  end

  it 'takes the first row of a name' do
    text = "## Locals\n- nova: /a.md\n- nova: /b.md\n"
    expect(index_of(text)).to eq([%w[nova /a.md]])
  end

  it 'has no pairs for a file that is not there' do
    expect(described_class.new('/no/such/CLAUDE.local.md').pairs).to eq([])
  end

  describe 'on stubbed indexes' do
    before do
      stub(Eli::Utf8).read('/moon/CLAUDE.local.md') do
        "## Locals\n- nova: /a.md\n- moon: /b.md\n"
      end
      stub(File).file?('/moon/CLAUDE.local.md') { true }
      stub(File).readable?('/moon/CLAUDE.local.md') { true }
      stub(File).file?('/sun/CLAUDE.local.md') { true }
      stub(File).readable?('/sun/CLAUDE.local.md') { false }
      dont_allow(Eli::Utf8).read('/sun/CLAUDE.local.md')
      stub(File).file?('/mars/CLAUDE.local.md') { false }
    end

    it 'gives the path of a name' do
      expect(described_class.new('/moon/CLAUDE.local.md').path('moon'))
        .to eq('/b.md')
    end

    it 'a readable index is not unread' do
      expect(described_class.new('/moon/CLAUDE.local.md').unread?).to eq(false)
    end

    it 'an index that is not readable is unread' do
      expect(described_class.new('/sun/CLAUDE.local.md').unread?).to eq(true)
    end

    it 'an index that is not there is not unread' do
      expect(described_class.new('/mars/CLAUDE.local.md').unread?).to eq(false)
    end

    it 'an index that is not readable gives no pairs' do
      expect(described_class.new('/sun/CLAUDE.local.md').pairs).to eq([])
    end
  end
end
