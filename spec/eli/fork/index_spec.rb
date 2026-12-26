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

  it 'takes the first row of a name' do
    text = "## Locals\n- nova: /a.md\n- nova: /b.md\n"
    expect(index_of(text)).to eq([%w[nova /a.md]])
  end

  it 'has no pairs for a file that is not there' do
    expect(described_class.new('/no/such/CLAUDE.local.md').pairs).to eq([])
  end
end
