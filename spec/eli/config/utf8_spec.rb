module Eli
  module Config
    RSpec.describe Utf8 do
      subject(:utf8) { described_class }

      let(:path) { 'moon.md' }
      let(:bytes) { "a\xFF\xFEb".b }
      let(:fixed) { "a\uFFFD\uFFFDb" }
      let(:raw) { "caf\u00e9".b }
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
    end
  end
end
