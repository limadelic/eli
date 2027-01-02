module Eli
  RSpec.describe Cukes::Features do
    Disk = Config::Disk

    subject(:features) { described_class.new('/dir') }

    context 'with one file as the path' do
      before do
        stub(Disk).file?('/dir/a.feature') { true }
      end

      it { expect(features.files('a.feature')).to eq(['a.feature']) }
    end

    context 'with a folder in a folder' do
      before do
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
      end

      it do
        expect(features.files('features')).to eq(['features/sub/x.feature'])
      end
    end

    context 'with a feature that is a dead link' do
      before do
        stub(Disk).file?('/dir/features') { false }
        stub(Disk).readable?('/dir/features') { true }
        stub(Disk).executable?('/dir/features') { true }
        stub(Disk).children('/dir/features') { %w[dead.feature] }
        stub(Disk).symlink?('/dir/features/dead.feature') { true }
        stub(Disk).exist?('/dir/features/dead.feature') { false }
        stub(Disk).directory?('/dir/features/dead.feature') { false }
      end

      it { expect(features.files('features')).to eq(['features/dead.feature']) }
    end

    context 'with skipped folders in the features folder' do
      before do
        stub(Disk).file?('/dir/features') { false }
        stub(Disk).readable?('/dir/features') { true }
        stub(Disk).executable?('/dir/features') { true }
        stub(Disk).children('/dir/features') do
          %w[a.feature node_modules vendor tmp .git]
        end
        stub(Disk).symlink?('/dir/features/a.feature') { false }
        stub(Disk).directory?('/dir/features/a.feature') { false }
      end

      it { expect(features.files('features')).to eq(['features/a.feature']) }
    end

    context 'with a folder that cannot be entered' do
      before do
        stub(Disk).file?('/dir/locked') { false }
        stub(Disk).readable?('/dir/locked') { true }
        stub(Disk).executable?('/dir/locked') { false }
      end

      it { expect { features.files('locked') }.to raise_error(Output::Error) }
    end

    context 'with a folder in a folder that cannot be read' do
      before do
        stub(Disk).file?('/dir/features') { false }
        stub(Disk).readable?('/dir/features') { true }
        stub(Disk).executable?('/dir/features') { true }
        stub(Disk).children('/dir/features') { %w[a.feature nox] }
        stub(Disk).symlink?('/dir/features/a.feature') { false }
        stub(Disk).directory?('/dir/features/a.feature') { false }
        stub(Disk).symlink?('/dir/features/nox') { false }
        stub(Disk).directory?('/dir/features/nox') { true }
        stub(Disk).readable?('/dir/features/nox') { false }
      end

      subject(:kept) { features.files('features') }

      it 'keeps the folder and the rest' do
        expect(kept).to eq(['features/a.feature', 'features/nox'])
      end
    end
  end
end
