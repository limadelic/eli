RSpec.describe Eli::CLI do
  include RR::DSL

  subject(:code) { described_class.new(words, 'home', 'mars').run }

  let(:usage) do
    "usage: eli global | pr | local | rules | solo | idol | fork | PATH...\n"
  end
  let(:stack) { Object.new }
  let(:patterns) { [] }
  let(:known) { false }

  before do
    stub(Eli::Settings::Stack).new('mars', 'home') { stack }
    stub(stack).patterns { patterns }
    stub(Eli::Pattern::Table).known? { known }
  end

  context 'with help' do
    let(:words) { %w[help] }

    it 'prints the usage and returns 0' do
      expect { expect(code).to eq(0) }.to output(usage).to_stdout
    end
  end

  context 'with rules' do
    let(:words) { %w[rules core] }
    let(:book) { Object.new }

    before do
      stub(Eli::Rulebook).new(%w[core]) { book }
      stub(book).code { 0 }
    end

    it 'returns the code of the rulebook' do
      expect(code).to eq(0)
    end
  end

  context 'with local and a file' do
    let(:words) { %w[local CLAUDE.local.md] }
    let(:lint) { Object.new }

    before do
      stub(Eli::Local::Run).new(%w[CLAUDE.local.md], 'mars') { lint }
      stub(lint).code { 2 }
    end

    it 'returns the code of local' do
      expect(code).to eq(2)
    end
  end

  context 'with local and another file' do
    let(:words) { %w[CLAUDE.local.md notes.md] }
    let(:files) { Object.new }

    before do
      dont_allow(Eli::Local::Run).new
      stub(Eli::Claude::Files).new(words) { files }
      stub(files).list { nil }
      stub(files).unrun { %w[notes.md] }
    end

    it 'names the file that does not run and returns 1' do
      expect { expect(code).to eq(1) }
        .to output('').to_stdout
        .and output(%(eli does not run "notes.md"\n)).to_stderr
    end
  end

  context 'with pr' do
    let(:words) { %w[pr] }
    let(:settings) { Object.new }
    let(:lines) { [] }
    let(:fault) { 0 }

    before do
      stub(Eli::Settings::Stack).new('mars') { settings }
      stub(settings).check { fault }
      stub(Eli::Pr).check('mars') { lines }
    end

    context 'with lines' do
      let(:lines) { ['pr/x is bad'] }

      it 'returns 1 for the lines' do
        expect(code).to eq(1)
      end

      it 'prints the lines to stdout' do
        expect { code }.to output("pr/x is bad\n").to_stdout
      end
    end

    context 'with no lines' do
      it 'returns 0' do
        expect(code).to eq(0)
      end

      it 'prints nothing to stdout' do
        expect { code }.to output('').to_stdout
      end
    end

    context 'with a settings fault' do
      let(:fault) { 2 }

      it 'returns the code of the settings' do
        expect(code).to eq(2)
      end
    end
  end

  context 'with pr and an extra word' do
    let(:words) { %w[pr main] }

    before { dont_allow(Eli::Pr).check }

    it 'names the extra word on stderr and returns 1' do
      expect { expect(code).to eq(1) }
        .to output('').to_stdout
        .and output("usage: pr takes no word\n").to_stderr
    end
  end

  context 'with pr and an error' do
    let(:words) { %w[pr] }
    let(:settings) { Object.new }

    before do
      stub(Eli::Settings::Stack).new('mars') { settings }
      stub(settings).check { 0 }
      stub(Eli::Pr).check('mars') { raise Eli::Error, 'bad config' }
    end

    it 'returns 2' do
      expect(code).to eq(2)
    end

    it 'prints the error on stderr' do
      expect { code }.to output("bad config\n").to_stderr
    end
  end

  context 'with global' do
    let(:words) { %w[global] }
    let(:lint) { Object.new }
    let(:lines) { [] }

    before do
      stub(Eli::Lint).new('global', 'home') { lint }
      stub(lint).lines { lines }
    end

    context 'with lines' do
      let(:lines) { ['~/.claude/CLAUDE.md:201 lines 201 > 200'] }

      it 'returns 1 for the lines' do
        expect(code).to eq(1)
      end

      it 'prints the lines to stdout' do
        expect { code }
          .to output("~/.claude/CLAUDE.md:201 lines 201 > 200\n").to_stdout
      end
    end

    context 'with no lines' do
      it 'returns 0 and prints nothing' do
        expect { expect(code).to eq(0) }.to output('').to_stdout
      end
    end
  end

  context 'with global and a path' do
    let(:words) { %w[global x.md] }

    before { dont_allow(Eli::Lint).new }

    it 'names the extra path on stderr and returns 1' do
      expect { expect(code).to eq(1) }
        .to output('').to_stdout
        .and output("usage: global takes no path\n").to_stderr
    end
  end

  context 'with a pattern word' do
    let(:words) { %w[solo moon] }
    let(:patterns) { ['solo'] }
    let(:known) { true }
    let(:word) { Object.new }

    before do
      stub(Eli::Pattern::Word).new('solo', %w[moon], 'mars', 'home') { word }
      stub(word).code { 0 }
    end

    it 'returns the code of the pattern' do
      expect(code).to eq(0)
    end
  end

  context 'with files that have rules' do
    let(:words) { %w[CLAUDE.md] }
    let(:files) { Object.new }
    let(:run) { Object.new }

    before do
      stub(Eli::Claude::Files).new(words) { files }
      stub(files).list { %w[CLAUDE.md] }
      stub(files).ruled? { true }
      stub(Eli::Claude::Run).new(%w[CLAUDE.md]) { run }
      stub(run).code { 0 }
    end

    it 'returns the code of the run' do
      expect(code).to eq(0)
    end
  end

  context 'with a word that does not run' do
    let(:words) { %w[agent] }
    let(:files) { Object.new }

    before do
      stub(Eli::Claude::Files).new(words) { files }
      stub(files).list { nil }
      stub(files).unrun { %w[agent] }
    end

    it 'names the word on stderr and returns 1' do
      expect { expect(code).to eq(1) }
        .to output('').to_stdout
        .and output(%(eli does not run "agent"\n)).to_stderr
    end
  end

  context 'with no word' do
    let(:words) { [] }
    let(:files) { Object.new }

    before do
      stub(Eli::Claude::Files).new([]) { files }
      stub(files).list { nil }
      stub(files).unrun { [] }
    end

    it 'prints the usage on stderr and returns 1' do
      expect { expect(code).to eq(1) }
        .to output('').to_stdout
        .and output(usage).to_stderr
    end
  end

  context 'with a bell in a word' do
    let(:words) { ["a\u0007b"] }
    let(:files) { Object.new }

    before do
      stub(Eli::Claude::Files).new(words) { files }
      stub(files).list { nil }
      stub(files).unrun { words }
    end

    it 'shows the bell as \x07 on stderr' do
      expect { expect(code).to eq(1) }
        .to output(%(eli does not run "a\\x07b"\n)).to_stderr
    end
  end
end
