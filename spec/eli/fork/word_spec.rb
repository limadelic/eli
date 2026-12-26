require 'fileutils'
require 'tmpdir'
require_relative '../../spec_helper'

RSpec.describe Eli::Pattern::Word do
  it 'refuses a fork with no folder' do
    code = nil
    expect { code = described_class.new('fork', []).code }
      .to output("usage: fork needs a folder\n").to_stderr
    expect(code).to eq(1)
  end

  it 'prints each finding and returns 1' do
    Dir.mktmpdir do |root|
      folder = File.join(root, 'moon')
      FileUtils.mkdir(folder)
      index = File.join(folder, 'CLAUDE.local.md')
      File.write(index, "## Locals\n- nova: /x\n")
      expect { expect(described_class.new('fork', [folder]).code).to eq(1) }
        .to output(/fork\/local nova is \/x, not/).to_stdout
    end
  end

  it 'returns 0 and prints nothing for a clean folder' do
    Dir.mktmpdir do |folder|
      expect { expect(described_class.new('fork', [folder]).code).to eq(0) }
        .not_to output.to_stdout
    end
  end
end
