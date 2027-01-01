module Eli
  module Output
    RSpec.describe Terminal do
      it('says a line on stdout') do
        expect { described_class.say('moon') }.to output("moon\n").to_stdout
      end

      it('warns a line on stderr') do
        expect { described_class.warn('moon') }.to output("moon\n").to_stderr
      end

      let(:expected) { "nothing to check in moon\n" }

      it('names nothing checked on stderr') do
        expect { described_class.nothing('moon') }.to output(expected).to_stderr
      end

      it('shows a control character as an escape') do
        expect { described_class.say("a\x01") }.to output("a\\x01\n").to_stdout
      end

      it('shows a bell on stdout as an escape') do
        expect { described_class.say("a\x07") }.to output("a\\x07\n").to_stdout
      end

      it('shows a bell on stderr as an escape') do
        expect { described_class.warn("a\x07") }.to output("a\\x07\n").to_stderr
      end

      describe 'show' do
        it('shows a null byte as \0') do
          expect(described_class.show("a\0b")).to eq('a\0b')
        end

        it('shows a control byte as \xNN') do
          expect(described_class.show("a\e")).to eq('a\x1b')
        end

        it('shows a vertical tab as \x0b') do
          expect(described_class.show("a\v")).to eq('a\x0b')
        end

        it('shows a low byte as \x01') do
          expect(described_class.show("a\x01")).to eq('a\x01')
        end

        it('shows a delete as \x7f') do
          expect(described_class.show("a\x7f")).to eq('a\x7f')
        end

        it('leaves tab and newline') do
          expect(described_class.show("a\tb\n")).to eq("a\tb\n")
        end

        it('leaves an accent and an emoji') do
          expect(described_class.show('café 🎉')).to eq('café 🎉')
        end
      end
    end
  end
end
