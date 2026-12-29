module Eli
  module Claude
    module Md
      RSpec.describe Blocks::Text do
        let(:line) { "say\u2028it on 12 dec" }

        it 'splits crlf and cr into lines' do
          expect(described_class.lines("a\r\nb\rc")).to eq(%w[a b c])
        end

        it 'keeps a trailing empty line' do
          expect(described_class.lines("a\n")).to eq(['a', ''])
        end

        it 'squeezes spaces to one' do
          expect(described_class.squeeze(' mars  moon ')).to eq('mars moon')
        end

        it 'squeezes spaces and a line break to one space' do
          expect(described_class.squeeze("x  \ny")).to eq('x y')
        end

        it 'squeezes a line separator to a space' do
          expect(described_class.squeeze(line)).to eq('say it on 12 dec')
        end

        it 'turns a line separator into a space' do
          expect(described_class.spaced("a\u2028b\u2029c")).to eq('a b c')
        end

        it 'turns a dash tab into a dash space' do
          expect(described_class.row("-\tsol")).to eq('- sol')
        end

        it 'turns a tab after two spaces into a stop at four' do
          expect(described_class.indent("  \tmars")).to eq('    mars')
        end

        it 'reads bytes that are not utf-8 as replacement characters' do
          expect(described_class.lines("a\xffb".b)).to eq(["a\uFFFDb"])
        end

        it 'reads a bom as nothing' do
          expect(described_class.lines("\uFEFF# mars\n")).to eq(['# mars', ''])
        end

        it 'keeps a tab between the words of a row' do
          expect(described_class.row("- mars:\tmoon")).to eq("- mars:\tmoon")
        end

        let(:got) { described_class.join(['  mars  ', ' moon ']) }

        it 'joins lines and trims the spaces at each edge' do
          expect(got).to eq("mars\nmoon")
        end

        it 'trims a tab at both ends' do
          expect(described_class.trim("\tmars\t")).to eq('mars')
        end
      end
    end
  end
end
