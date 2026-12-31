module Eli
  RSpec.describe Cukes::Run do
    subject(:run) { described_class.new(argv, '/dir') }

    let(:argv) { [] }

    before do
      stub(Cukes::Legible).new([]) { stub!.findings { [] } }
    end

    context 'with a missing path' do
      let(:argv) { ['nope'] }

      before do
        stub(Config::Disk).exist?('/dir/nope') { false }
      end

      it 'names the missing path' do
        expect { run.code }.to output("no file nope\n").to_stderr
      end

      it('returns 1') { expect(run.code).to eq(1) }
    end

    context 'with one file as the path' do
      let(:argv) { ['a.feature'] }

      before do
        stub(Config::Disk).exist?('/dir/a.feature') { true }
        stub(Config::Disk).file?('/dir/a.feature') { true }
        stub(Config::Disk).readable?('/dir/a.feature') { true }
        mock(Config::Disk).read('/dir/a.feature') { 'Feature: Clean' }
      end

      it('reads only that file and returns 0') { expect(run.code).to eq(0) }
    end

    context 'with a feature that cannot be read' do
      let(:argv) { ['a.feature'] }

      before do
        stub(Config::Disk).exist?('/dir/a.feature') { true }
        stub(Config::Disk).file?('/dir/a.feature') { true }
        stub(Config::Disk).readable?('/dir/a.feature') { false }
      end

      it 'names the file and returns 1' do
        expect { run.code }.to output("a.feature cannot be read\n").to_stdout
      end

      it('returns 1') { expect(run.code).to eq(1) }
    end

    context 'with skipped folders in the features folder' do
      before do
        stub(Config::Disk).exist?('/dir/features') { true }
        stub(Config::Disk).file?('/dir/features') { false }
        stub(Config::Disk).children('/dir/features') do
          %w[a.feature node_modules vendor tmp .git]
        end
        stub(Config::Disk).symlink?('/dir/features/a.feature') { false }
        stub(Config::Disk).directory?('/dir/features/a.feature') { false }
        stub(Config::Disk).readable?('/dir/features/a.feature') { true }
        mock(Config::Disk).read('/dir/features/a.feature') { 'Feature: Clean' }
      end

      it('reads only the feature and returns 0') { expect(run.code).to eq(0) }
    end

    context 'with a feature that is not UTF-8' do
      let(:argv) { ['a.feature'] }

      before do
        stub(Config::Disk).exist?('/dir/a.feature') { true }
        stub(Config::Disk).file?('/dir/a.feature') { true }
        stub(Config::Disk).readable?('/dir/a.feature') { true }
        stub(Config::Disk).read('/dir/a.feature') { raise Config::Utf16, 'x' }
      end

      it { expect { run.code }.to output("a.feature is not UTF-8\n").to_stdout }
      it('returns 1') { expect(run.code).to eq(1) }
    end
  end
end
