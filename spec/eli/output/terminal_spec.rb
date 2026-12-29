module Eli
  module Output
    RSpec.describe Terminal do
      it('says a line on stdout') do
        expect { described_class.say('moon') }.to output("moon\n").to_stdout
      end

      it('warns a line on stderr') do
        expect { described_class.warn('moon') }.to output("moon\n").to_stderr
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
    end
  end
end
