module Eli
  RSpec.describe Cukes::Run do
    Disk = Config::Disk
    Utf16 = Config::Utf16
    Legible = Cukes::Legible

    subject(:run) { described_class.new(argv, '/dir') }

    let(:argv) { [] }

    before do
      stub(Legible).new([]) { stub!.findings { [] } }
    end

    context 'with a missing path' do
      let(:argv) { ['nope'] }

      before do
        stub(Disk).exist?('/dir/nope') { false }
      end

      it 'names the missing path' do
        expect { run.code }.to output("no file nope\n").to_stderr
      end

      it('returns 2') { expect(run.code).to eq(2) }
    end

    context 'with two paths' do
      let(:argv) { %w[a.feature b.feature] }

      it 'names the usage' do
        expect { run.code }.to output("usage: eli cukes [PATH]\n").to_stderr
      end

      it('returns 1') { expect(run.code).to eq(1) }
    end

    context 'with one file as the path' do
      let(:argv) { ['a.feature'] }

      before do
        stub(Disk).exist?('/dir/a.feature') { true }
        stub(Disk).file?('/dir/a.feature') { true }
        stub(Disk).readable?('/dir/a.feature') { true }
        mock(Disk).read('/dir/a.feature') { 'Feature: Clean' }
      end

      it('reads only that file and returns 0') { expect(run.code).to eq(0) }
    end

    context 'with a feature that cannot be read' do
      let(:argv) { ['a.feature'] }

      before do
        stub(Disk).exist?('/dir/a.feature') { true }
        stub(Disk).file?('/dir/a.feature') { true }
        stub(Disk).readable?('/dir/a.feature') { false }
      end

      it 'names the file and returns 2' do
        expect { run.code }.to output("a.feature cannot be read\n").to_stdout
      end

      it('returns 2') { expect(run.code).to eq(2) }
    end

    context 'with skipped folders in the features folder' do
      before do
        stub(Disk).exist?('/dir/features') { true }
        stub(Disk).file?('/dir/features') { false }
        stub(Disk).readable?('/dir/features') { true }
        stub(Disk).executable?('/dir/features') { true }
        stub(Disk).children('/dir/features') do
          %w[a.feature node_modules vendor tmp .git]
        end
        stub(Disk).symlink?('/dir/features/a.feature') { false }
        stub(Disk).directory?('/dir/features/a.feature') { false }
        stub(Disk).readable?('/dir/features/a.feature') { true }
        mock(Disk).read('/dir/features/a.feature') { 'Feature: Clean' }
      end

      it('reads only the feature and returns 0') { expect(run.code).to eq(0) }
    end

    context 'with a feature that is not UTF-8' do
      let(:argv) { ['a.feature'] }

      before do
        stub(Disk).exist?('/dir/a.feature') { true }
        stub(Disk).file?('/dir/a.feature') { true }
        stub(Disk).readable?('/dir/a.feature') { true }
        stub(Disk).read('/dir/a.feature') { raise Utf16, 'x' }
      end

      it { expect { run.code }.to output("a.feature is not UTF-8\n").to_stdout }
      it('returns 1') { expect(run.code).to eq(1) }
    end

    context 'with a folder in the features folder' do
      before do
        stub(Disk).exist?('/dir/features') { true }
        stub(Disk).file?('/dir/features') { false }
        stub(Disk).readable?('/dir/features') { true }
        stub(Disk).executable?('/dir/features') { true }
        stub(Disk).children('/dir/features') { %w[sub] }
        stub(Disk).symlink?('/dir/features/sub') { false }
        stub(Disk).directory?('/dir/features/sub') { true }
        stub(Disk).file?('/dir/features/sub') { false }
        stub(Disk).readable?('/dir/features/sub') { true }
        stub(Disk).executable?('/dir/features/sub') { true }
        stub(Disk).children('/dir/features/sub') { %w[x.feature] }
        stub(Disk).symlink?('/dir/features/sub/x.feature') { false }
        stub(Disk).directory?('/dir/features/sub/x.feature') { false }
        stub(Disk).readable?('/dir/features/sub/x.feature') { true }
        mock(Disk).read('/dir/features/sub/x.feature') { 'Feature: Clean' }
      end

      it('reads the folder') { expect(run.code).to eq(0) }

      let(:expected) { "nothing to check in features/sub/x.feature\n" }

      it 'names the feature with no scenario' do
        expect { run.code }.to output(expected).to_stderr
      end
    end

    context 'with a file that is not a feature in the features folder' do
      before do
        stub(Disk).exist?('/dir/features') { true }
        stub(Disk).file?('/dir/features') { false }
        stub(Disk).readable?('/dir/features') { true }
        stub(Disk).executable?('/dir/features') { true }
        stub(Disk).children('/dir/features') { %w[README.md] }
        stub(Disk).symlink?('/dir/features/README.md') { false }
        stub(Disk).directory?('/dir/features/README.md') { false }
      end

      it('skips the file and returns 0') { expect(run.code).to eq(0) }

      let(:expected) { "nothing to check in features\n" }

      it 'names the features folder with no feature' do
        expect { run.code }.to output(expected).to_stderr
      end
    end

    context 'with a feature that has no scenario' do
      let(:argv) { ['a.feature'] }

      before do
        stub(Disk).exist?('/dir/a.feature') { true }
        stub(Disk).file?('/dir/a.feature') { true }
        stub(Disk).readable?('/dir/a.feature') { true }
        stub(Disk).read('/dir/a.feature') { 'Fearure: Typo' }
      end

      let(:expected) { "nothing to check in a.feature\n" }

      it 'names the feature' do
        expect { run.code }.to output(expected).to_stderr
      end

      it('returns 0') { expect(run.code).to eq(0) }
    end

    context 'with a folder that cannot be entered' do
      let(:argv) { ['locked'] }

      before do
        stub(Disk).exist?('/dir/locked') { true }
        stub(Disk).file?('/dir/locked') { false }
        stub(Disk).readable?('/dir/locked') { true }
        stub(Disk).executable?('/dir/locked') { false }
      end

      it 'names the folder' do
        expect { run.code }.to raise_error('locked cannot be read')
      end
    end

    context 'with a folder in the features folder that cannot be entered' do
      before do
        stub(Disk).exist?('/dir/features') { true }
        stub(Disk).file?('/dir/features') { false }
        stub(Disk).readable?('/dir/features') { true }
        stub(Disk).executable?('/dir/features') { true }
        stub(Disk).children('/dir/features') { %w[sub] }
        stub(Disk).symlink?('/dir/features/sub') { false }
        stub(Disk).directory?('/dir/features/sub') { true }
        stub(Disk).file?('/dir/features/sub') { false }
        stub(Disk).readable?('/dir/features/sub') { true }
        stub(Disk).executable?('/dir/features/sub') { false }
      end

      it 'names the sub folder' do
        expect { run.code }.to raise_error('features/sub cannot be read')
      end
    end
  end
end
