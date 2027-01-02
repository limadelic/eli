module Eli
  RSpec.describe CLI do
    subject(:code) { described_class.new(words, 'home', 'mars').run }

    let(:usage) do
      'usage: eli global [spec] | pr | local | rules | cukes | dsl | langs | ' \
        "solo | idol | fork | PATH...\n"
    end

    let(:stack) { Object.new }
    let(:halted) { false }

    before do
      stub(Config::Layers::Stack).new('mars', 'home') { stack }
      stub(stack).patterns { {} }
      stub(stack).halted? { halted }
    end

    shared_examples 'a word that does not run' do
      it 'returns 1' do
        expect(code).to eq(1)
      end

      it 'names it on stderr' do
        expect { code }.to output(text).to_stderr
      end
    end

    context 'with help' do
      let(:words) { %w[help] }

      it 'prints the usage' do
        expect { code }.to output(usage).to_stdout
      end

      it 'returns 0' do
        expect(code).to eq(0)
      end
    end

    context 'with a flag after a command' do
      let(:words) { %w[global --help] }
      let(:text) { "eli has no flags, type eli help\n" }

      include_examples 'a word that does not run'
    end

    context 'with a flag alone' do
      let(:words) { %w[-h] }
      let(:text) { "eli has no flags, type eli help\n" }

      include_examples 'a word that does not run'
    end

    context 'with rules' do
      let(:words) { %w[rules core] }

      before do
        stub(Claude::Local::Rulebook).new(%w[core]) { stub!.code { 3 } }
      end

      it 'returns the code of the rulebook' do
        expect(code).to eq(3)
      end
    end

    context 'with rules and a word too many' do
      let(:words) { %w[rules core fork] }
      let(:text) { "usage: eli rules [core|fork|local]\n" }

      include_examples 'a word that does not run'
    end

    context 'with cukes' do
      let(:words) { %w[cukes] }

      before do
        mock(Cukes::Run).new([], 'mars') { stub!.code { 3 } }
      end

      it 'returns the code of cukes' do
        expect(code).to eq(3)
      end
    end

    context 'with a local file alone' do
      let(:words) { %w[CLAUDE.local.md] }

      before do
        mock(Claude::Local::Run).new(%w[CLAUDE.local.md], 'mars', 'home') do
          stub!.code { 3 }
        end
      end

      it 'returns the code of local' do
        expect(code).to eq(3)
      end
    end

    context 'with local and a file' do
      let(:words) { %w[local CLAUDE.local.md] }

      before do
        mock(Claude::Local::Run).new(%w[CLAUDE.local.md], 'mars', 'home') do
          stub!.code { 3 }
        end
      end

      it 'returns the code of local' do
        expect(code).to eq(3)
      end
    end

    context 'with a report' do
      let(:words) { %w[pr] }

      before do
        mock(Output::Report).new(%w[pr], 'mars', 'home') { stub!.code { 3 } }
      end

      it 'returns the code of the report' do
        expect(code).to eq(3)
      end
    end

    context 'with global' do
      let(:words) { %w[global] }
      let(:report) { Output::Report }

      before do
        mock(report).new(%w[global], 'mars', 'home') { stub!.code { 3 } }
      end

      it 'returns the code of the report' do
        expect(code).to eq(3)
      end
    end

    context 'with a report that raises an error' do
      let(:words) { %w[pr] }

      before do
        mock(Output::Report).new(%w[pr], 'mars', 'home') do
          stub!.code { raise Output::Error, 'bad config' }
        end
      end

      it 'returns 2' do
        expect(code).to eq(2)
      end

      it 'prints the error' do
        expect { code }.to output("bad config\n").to_stderr
      end
    end

    context 'with a folder that is gone' do
      let(:gone) { "this folder is gone, cd to a folder that exists\n" }
      subject(:code) { described_class.new(%w[global], 'home', nil).run }

      it 'returns 2' do
        expect(code).to eq(2)
      end

      it 'prints the gone folder on stderr' do
        expect { code }.to output(gone).to_stderr
      end
    end

    context 'with help and a folder that is gone' do
      subject(:code) { described_class.new(%w[help], 'home', nil).run }

      it 'prints the usage' do
        expect { code }.to output(usage).to_stdout
      end
    end

    context 'with a pattern word' do
      let(:words) { %w[solo moon] }

      before do
        stub(Claude::Patterns::Word).new('solo', %w[moon], 'mars', 'home') do
          stub!.code { 3 }
        end
      end

      it 'returns the code of the pattern' do
        expect(code).to eq(3)
      end
    end

    context 'with files that have rules' do
      let(:words) { %w[CLAUDE.md] }

      let(:files) { Object.new }

      before do
        stub(Claude::Files).new(words) { files }
        stub(files).list { words }
        stub(files).ruled? { true }
        stub(Claude::Run)
          .new(words, 'mars', 'home', Claude::Local::Files::Lint) do
          stub!.code { 3 }
        end
      end

      it 'returns the code of the run' do
        expect(code).to eq(3)
      end

      context 'with another file and a local one' do
        let(:words) { %w[CLAUDE.local.md notes.md] }

        before do
          dont_allow(Claude::Local::Run).new
        end

        it 'returns the code of the run' do
          expect(code).to eq(3)
        end
      end
    end

    context 'with a folder that has nothing to check' do
      let(:words) { %w[moon] }
      let(:files) { Object.new }

      before do
        stub(Claude::Files).new(words) { files }
        stub(files).list { [] }
        stub(files).ruled? { true }
        stub(Claude::Run)
          .new([], 'mars', 'home', Claude::Local::Files::Lint) do
          stub!.code { 0 }
        end
      end

      it 'names the folder' do
        expect { code }.to output("nothing to check in moon\n").to_stderr
      end

      it('returns the code of the run') { expect(code).to eq(0) }
    end

    context 'with words that do not run' do
      let(:files) { Object.new }

      before do
        stub(Claude::Files).new(words) { files }
        stub(files).list { nil }
        stub(files).unrun { words }
      end

      context 'with a name' do
        let(:words) { %w[agent] }
        let(:text) { %(eli does not run "agent"\n) }

        include_examples 'a word that does not run'
      end

      context 'with no word' do
        let(:words) { [] }
        let(:text) { usage }

        include_examples 'a word that does not run'
      end

      context 'with a bell' do
        let(:words) { ["a\u0007b"] }
        let(:text) { %(eli does not run "a\\x07b"\n) }

        include_examples 'a word that does not run'
      end

      context 'with a config that does not parse' do
        let(:words) { %w[sol] }
        let(:halted) { true }

        before do
          mock(stack).check { raise Output::Error, ".eli.yml:3 does not parse" }
        end

        it 'returns 2' do
          expect(code).to eq(2)
        end

        it 'prints the parse line on stderr' do
          expect { code }.to output(".eli.yml:3 does not parse\n").to_stderr
        end
      end

      context 'with no word and a config that does not parse' do
        let(:words) { [] }
        let(:halted) { true }
        let(:text) { usage }

        before do
          dont_allow(stack).check
        end

        include_examples 'a word that does not run'
      end
    end
  end
end
