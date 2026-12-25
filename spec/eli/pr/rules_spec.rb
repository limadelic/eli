require 'fileutils'
require 'tmpdir'

RSpec.describe Eli::Pr::Rules do
  it 'reads the branches of pr.yml' do
    expect(described_class.new.branches).to eq(%w[main wip done])
  end

  it 'reads the max and min of the done size of pr.yml' do
    expect(described_class.new.max).to eq('files' => 100, 'lines' => 5000)
    expect(described_class.new.min).to eq('files' => 50, 'lines' => 2000)
  end

  context 'with another pr.yml in a tmp folder' do
    let(:dir) { Dir.mktmpdir }

    before do
      File.write(File.join(dir, 'pr.yml'), <<~YAML)
        branches: [main, wip, sol]
        done:
          min: { files: 10, lines: 300 }
          max: { files: 20, lines: 600 }
      YAML
      stub_const('Eli::Template::DIR', dir)
    end

    after { FileUtils.remove_entry(dir) }

    it 'reads the branches from the tmp pr.yml' do
      expect(described_class.new.branches).to eq(%w[main wip sol])
    end

    it 'reads the max and min from the tmp pr.yml' do
      expect(described_class.new.max).to eq('files' => 20, 'lines' => 600)
      expect(described_class.new.min).to eq('files' => 10, 'lines' => 300)
    end

    it 'changes the branch check' do
      expect(Eli::Pr::Strays.new(%w[main wip moon], []).lines)
        .to eq(['pr/branches moon is not main, wip or sol'])
    end

    it 'changes the wip size check' do
      diff = instance_double(Eli::Pr::Diff, files: 21, added: 0)

      expect(Eli::Pr::Wip.new(%w[main wip], diff).lines)
        .to eq(['pr/size wip has 21 files and no done'])
    end

    it 'changes the done max check' do
      diff = instance_double(Eli::Pr::Diff, files: 21, added: 0)

      expect(Eli::Pr::Done.new(%w[main done], diff).lines)
        .to eq(['pr/size done has 21 files, max is 20'])
    end

    it 'changes the done min check' do
      diff = instance_double(Eli::Pr::Diff, files: 10, added: 0)

      expect(Eli::Pr::Done.new(%w[main done], diff).lines)
        .to eq(
          [
            'pr/size done has 10 files and 0 lines, ' \
                            'min is over 10 files or over 300 lines'
          ]
        )
    end
  end
end
