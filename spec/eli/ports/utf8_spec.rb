module Eli
  module Ports
    RSpec.describe Utf8 do
      subject(:utf8) { described_class }

      let(:path) { 'moon.md' }
      let(:bytes) { "a\xFF\xFEb".b }
      let(:fixed) { "a\uFFFD\uFFFDb" }
      let(:raw) { "caf\u00e9".b }
      let(:mixed) { 'café 🎉' }
      let(:low) { "a\x01" }
      let(:why) { 'moon.md is not UTF-8' }

      describe 'read' do
        before { stub(Disk).bytes(path) { bytes } }

        it('reads a mark in the middle') do
          expect(utf8.read(path)).to eq(fixed)
        end

        context 'with a UTF-16 LE mark at the start' do
          let(:bytes) { "\uFEFFmoon".encode('UTF-16LE').b }

          it('raises') { expect { utf8.read(path) }.to raise_error(Wide, why) }
        end

        context 'with a UTF-16 BE mark at the start' do
          let(:bytes) { "\uFEFFmoon".encode('UTF-16BE').b }

          it('raises') { expect { utf8.read(path) }.to raise_error(Wide, why) }
        end
      end

      it('reads bytes as UTF-8') { expect(utf8.of(raw)).to eq('café') }

      it('scrubs a bad byte') { expect(utf8.of("a\xFFb".b)).to eq("a\uFFFDb") }

      it('unescapes a space') { expect(utf8.unescape('a%20b')).to eq('a b') }

      it('keeps the text') do
        expect { utf8.of(raw) }.not_to change(raw, :encoding)
      end

      it('shows a null byte as \0') { expect(utf8.show("a\0b")).to eq('a\0b') }

      it('shows a control byte as \xNN') do
        expect(utf8.show("a\e")).to eq('a\x1b')
      end

      it('shows a vertical tab as \x0b') do
        expect(utf8.show("a\v")).to eq('a\x0b')
      end

      it('shows a low byte as \x01') { expect(utf8.show(low)).to eq('a\x01') }

      it('shows a delete as \x7f') { expect(utf8.show("a\x7f")).to eq('a\x7f') }

      it('leaves tab and newline') do
        expect(utf8.show("a\tb\n")).to eq("a\tb\n")
      end

      it('leaves an accent and an emoji') do
        expect(utf8.show(mixed)).to eq(mixed)
      end
    end
  end
end
