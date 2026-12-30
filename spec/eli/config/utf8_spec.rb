module Eli
  module Config
    RSpec.describe Utf8 do
      subject(:utf8) { described_class }

      let(:raw) { "caf\u00e9".b }
      let(:ascii) { '%C3%A9'.encode('US-ASCII') }

      it('reads bytes as UTF-8') { expect(utf8.of(raw)).to eq('café') }

      it('scrubs a bad byte') { expect(utf8.of("a\xFFb".b)).to eq("a\uFFFDb") }

      it('unescapes a space') { expect(utf8.unescape('a%20b')).to eq('a b') }

      it('unescapes bytes as UTF-8') do
        expect(utf8.unescape('%C3%A9')).to eq('é')
      end

      it('keeps a broken escape') { expect(utf8.unescape('%zz')).to eq('%zz') }

      it('keeps a lone percent') { expect(utf8.unescape('100%')).to eq('100%') }

      it('keeps a plus') { expect(utf8.unescape('a+b')).to eq('a+b') }

      it('unescapes a text with é and a space') do
        expect(utf8.unescape('é%20a')).to eq('é a')
      end

      it('gives UTF-8 for an escape in US-ASCII') do
        expect(utf8.unescape(ascii).encoding.name).to eq('UTF-8')
      end

      it('keeps the encoding of the text') do
        expect(utf8.unescape('%C3%A9').encoding.name).to eq('UTF-8')
      end

      it('keeps the text') do
        expect { utf8.of(raw) }.not_to change(raw, :encoding)
      end
    end
  end
end
