module Eli
  RSpec.describe Output::Report do
    subject(:code) { described_class.new(words, 'mars', 'home').code }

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

      context 'with a config that cannot be read' do
        before do
          stub(Pr::Run).check('mars', 'home') do
            raise Output::Error, 'x cannot be read'
          end
          dont_allow(stack).new
        end

        it 'raises the error before the settings print' do
          expect { code }.to raise_error(Output::Error, 'x cannot be read')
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
        expect { code }.to output("usage: eli pr\n").to_stderr
      end
    end

    context 'with global' do
      let(:words) { %w[global] }
      let(:lines) { [] }
      let(:unknown) { [] }
      let(:lint) { Object.new }

      before do
        stub(lint).blank? { false }
        stub(lint).lines { lines }
        stub(lint).unknown { unknown }
        stub(Claude::Global::Lint).new('home', 'mars') { lint }
      end

      context 'with an unknown key' do
        let(:unknown) { ['~/.claude/.eli.yml unknown key globl'] }

        it 'returns 2' do
          expect(code).to eq(2)
        end

        let(:named) { "~/.claude/.eli.yml unknown key globl\n" }

        it 'names the key on stderr' do
          expect { code }.to output(named).to_stderr
        end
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

    context 'with global and an empty file' do
      let(:words) { %w[global] }
      let(:unknown) { [] }
      let(:lint) { Object.new }

      let(:message) { "nothing to check in ~/.claude/CLAUDE.md\n" }

      before do
        stub(lint).blank? { true }
        stub(lint).file { '~/.claude/CLAUDE.md' }
        stub(lint).unknown { unknown }
        stub(Claude::Global::Lint).new('home', 'mars') { lint }
      end

      it 'names the empty file on stderr' do
        expect { code }.to output(message).to_stderr
      end

      it 'returns 0' do
        expect(code).to eq(0)
      end

      context 'with an unknown key' do
        let(:unknown) { ['~/.claude/.eli.yml unknown key nope'] }
        let(:named) { "#{message}~/.claude/.eli.yml unknown key nope\n" }

        it 'returns 2' do
          expect(code).to eq(2)
        end

        it 'names the key on stderr' do
          expect { code }.to output(named).to_stderr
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
        expect { code }.to output("usage: eli global [spec]\n").to_stderr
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

    context 'with global spec and a path' do
      let(:words) { %w[global spec x.md] }
      let(:lint) { Claude::Global::Lint }

      before do
        dont_allow(lint).new
      end

      it 'returns 1' do
        expect(code).to eq(1)
      end

      it 'names the extra path on stderr' do
        expect { code }.to output("usage: eli global [spec]\n").to_stderr
      end
    end

    context 'with pr and an error' do
      let(:words) { %w[pr] }
      let(:error) { Output::Error }
      let(:stack) { Config::Layers::Stack }
      let(:checker) { Pr::Run }

      before do
        stub(stack).new('mars', 'home') { stub!.check { 0 } }
        stub(checker).check('mars', 'home') { raise error, 'bad pr' }
      end

      it 'raises the error' do
        expect { code }.to raise_error(error, 'bad pr')
      end
    end
  end
end
