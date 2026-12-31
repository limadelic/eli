module Eli
  RSpec.describe CLI do
    subject(:code) { described_class.new(words, 'home', 'mars').run }

    let(:usage) do
      'usage: eli global [spec] | pr | local | rules | cukes | langs | ' \
        "solo | idol | fork | PATH...\n"
    end

    before do
      stub(Config::Layers::Stack).new('mars', 'home') { stub!.patterns { {} } }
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

    context 'with rules' do
      let(:words) { %w[rules core] }

      before do
        stub(Claude::Local::Rulebook).new(%w[core]) { stub!.code { 3 } }
      end

      it 'returns the code of the rulebook' do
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

    context 'with pr' do
      let(:words) { %w[pr] }
      let(:lines) { [] }
      let(:fault) { 0 }
      let(:stack) { Config::Layers::Stack }

      before do
        stub(stack).new('mars', 'home') { stub!.check { fault } }
        stub(Pr::Run).check('mars', 'home') { lines }
      end

      context 'with lines' do
        let(:lines) { ['pr/x is bad'] }

        it 'returns 1' do
          expect(code).to eq(1)
        end

        it 'prints the lines' do
          expect { code }.to output("pr/x is bad\n").to_stdout
        end
      end

      context 'with no lines' do
        it 'returns 0' do
          expect(code).to eq(0)
        end
      end

      context 'with a settings fault' do
        let(:fault) { 3 }

        it 'returns the code of the settings' do
          expect(code).to eq(3)
        end
      end

      context 'with an error' do
        let(:lines) { raise Output::Error, 'bad config' }

        it 'returns 2' do
          expect(code).to eq(2)
        end

        it 'prints the error' do
          expect { code }.to output("bad config\n").to_stderr
        end
      end
    end

    context 'with pr and an extra word' do
      let(:words) { %w[pr main] }

      before do
        dont_allow(Pr::Run).check
      end

      it 'returns 1' do
        expect(code).to eq(1)
      end

      it 'names the extra word on stderr' do
        expect { code }.to output("usage: pr takes no word\n").to_stderr
      end
    end

    context 'with global' do
      let(:words) { %w[global] }
      let(:lines) { [] }

      before do
        stub(Claude::Global::Lint).new('home', 'mars') { stub!.lines { lines } }
      end

      context 'with lines' do
        let(:lines) { ['~/.claude/CLAUDE.md:201 lines 201 > 200'] }

        it 'returns 1' do
          expect(code).to eq(1)
        end

        let(:printed) { "~/.claude/CLAUDE.md:201 lines 201 > 200\n" }
        it 'prints the lines' do
          expect { code }.to output(printed).to_stdout
        end
      end

      context 'with no lines' do
        it 'returns 0' do
          expect(code).to eq(0)
        end
      end
    end

    context 'with global and a path' do
      let(:words) { %w[global x.md] }

      before do
        dont_allow(Claude::Global::Lint).new
      end

      it 'returns 1' do
        expect(code).to eq(1)
      end

      it 'names the extra path on stderr' do
        expect { code }.to output("usage: global takes no path\n").to_stderr
      end
    end

    context 'with global spec' do
      let(:words) { %w[global spec] }

      before do
        stub(Claude::Global::Lint).new('home', 'mars') do
          stub!.spec { 'the spec' }
        end
      end

      it 'prints the text of the lint' do
        expect { code }.to output("the spec\n").to_stdout
      end

      it 'returns 0' do
        expect(code).to eq(0)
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
    end
  end
end
