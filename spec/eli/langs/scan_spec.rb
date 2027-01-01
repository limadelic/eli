require_relative '../../../lib/eli/langs/scan'

module Eli
  module Langs
    RSpec.describe Scan do
      Disk = Config::Disk

      subject(:findings) { described_class.new('/dir', 'a.pl').findings }

      let(:readable) { true }
      let(:py) { 'python3' }
      let(:pl) { 'perl' }

      before do
        stub(Disk).file?('/dir/a.pl') { true }
        stub(Disk).symlink?('/dir/a.pl') { false }
        stub(Disk).bytes('/dir/a.pl') { '' }
        stub(Disk).readable?('/dir/a.pl') { readable }
      end

      def scan(text, file = 'run.sh')
        stub(Disk).file?("/dir/#{file}") { true }
        stub(Disk).symlink?("/dir/#{file}") { false }
        stub(Disk).bytes("/dir/#{file}") { text }
        stub(Disk).readable?("/dir/#{file}") { true }
        described_class.new('/dir', file).findings
      end

      def silent(text, file = 'run.sh')
        expect(scan(text, file)).to eq([])
      end

      def named(text, file = 'run.sh', kind = 'python')
        expect(scan(text, file)).to eq(["#{file}:1 #{kind}, write it in ruby"])
      end

      it 'marks an empty file by its extension' do
        expect(findings).to eq(['a.pl:1 perl, write it in ruby'])
      end

      context 'when it cannot be read' do
        let(:readable) { false }
        subject(:note) { described_class.new('/dir', 'a.pl').note }

        before { stub(Disk).lost?('/dir/a.pl') { false } }

        it('finds nothing') { expect(findings).to eq([]) }

        context 'when noted' do
          before do
            mock(Disk).unread('a.pl', '/dir/a.pl') do
              'a.pl cannot be read, check its permissions'
            end
          end

          it('notes it') do
            expect(note).to eq('a.pl cannot be read, check its permissions')
          end
        end
      end

      context 'when the link is dead' do
        subject(:bad) { described_class.new('/dir', 'bad.sh').note }

        before do
          stub(Disk).lost?('/dir/bad.sh') { true }
          mock(Disk).unread('bad.sh', '/dir/bad.sh') do
            'bad.sh cannot be read, its link is dead'
          end
        end

        it { expect(bad).to eq('bad.sh cannot be read, its link is dead') }
      end

      context 'when its folder cannot be searched' do
        subject(:note) { described_class.new('/dir', 'a.pl').note }

        before do
          stub(Disk).file?('/dir/a.pl') { false }
          stub(Disk).lost?('/dir/a.pl') { true }
          mock(Disk).unread('a.pl', '/dir/a.pl') do
            'a.pl cannot be read, check its permissions'
          end
        end

        it('notes it') do
          expect(note).to eq('a.pl cannot be read, check its permissions')
        end
      end

      context 'when the file is deleted' do
        before { stub(Disk).file?('/dir/a.pl') { false } }

        it('is silent') { expect(findings).to eq([]) }
      end

      context 'when the link works' do
        subject(:ok) { described_class.new('/dir', 'ok.sh').findings }

        before do
          stub(Disk).file?('/dir/ok.sh') { true }
          stub(Disk).symlink?('/dir/ok.sh') { true }
          stub(Disk).exist?('/dir/ok.sh') { true }
        end

        it { expect(ok).to eq([]) }
      end

      context 'when the link is to a folder' do
        subject(:dir) { described_class.new('/dir', 'dir.sh').findings }

        before do
          stub(Disk).file?('/dir/dir.sh') { false }
          stub(Disk).symlink?('/dir/dir.sh') { true }
          stub(Disk).exist?('/dir/dir.sh') { true }
        end

        it { expect(dir).to eq([]) }
      end

      it('leaves a shell comment') { silent("# #{py} -c x") }
      it('leaves an indented comment') { silent("  # #{py} -c x") }
      it('leaves a ruby comment') { silent("# #{py} -c x", 'run.rb') }
      it('leaves a yml comment') { silent("run: |\n # #{py} -c x", 'ci.yml') }
      it('leaves a markdown heading') { silent("# #{py} -c x", 'a.md') }
      it('names perl after comment') { named("# #{pl} -e 1", 'run.pl', pl) }
      it('names python after a comment') { named("# note\nprint(1)", 'a.py') }
      it('names perl with only a comment') { named('# note', 'a.pl', 'perl') }
      it('leaves a later shebang') { silent("\n\n\n\n#!/usr/bin/env #{py}") }
      it('names a shebang') { named("#!/usr/bin/env #{py}") }
      it('names a command with a comment') { named("#{py} -c x # note") }
      it('names a command after a hash') { named("echo \"#\" && #{py} -c x") }
    end
  end
end
