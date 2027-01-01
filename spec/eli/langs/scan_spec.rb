require_relative '../../../lib/eli/langs/scan'

module Eli
  module Langs
    RSpec.describe Scan do
      Disk = Config::Disk

      subject(:findings) { described_class.new('/dir', 'a.pl').findings }

      let(:readable) { true }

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

        it('says so') { expect(findings).to eq(['a.pl cannot be read']) }
      end

      it('leaves a shell comment') { silent('# python3 -c x') }
      it('leaves an indented comment') { silent('  # python3 -c x') }
      it('leaves a ruby comment') { silent('# python3 -c x', 'run.rb') }
      it('leaves a yml comment') { silent("run: |\n # python3 -c x", 'ci.yml') }
      it('leaves a markdown heading') { silent('# python3 -c x', 'a.md') }
      it('names perl after comment') { named('# perl -e 1', 'run.pl', 'perl') }
      it('names python after a comment') { named("# note\nprint(1)", 'a.py') }
      it('names perl with only a comment') { named('# note', 'a.pl', 'perl') }
      it('leaves a later shebang') { silent("\n\n\n\n#!/usr/bin/env python3") }
      it('names a shebang') { named('#!/usr/bin/env python3') }
      it('names a command with a comment') { named('python3 -c x # note') }
      it('names a command after a hash') { named('echo "#" && python3 -c x') }
    end
  end
end
