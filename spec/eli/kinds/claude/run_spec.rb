require_relative '../../../spec_helper'

module Eli
  module Kinds
    module Claude
      RSpec.describe Run do
        subject(:run) { described_class.new(files, '/proj', '/home', locals) }

        let(:files) { %w[mars/SKILL.md moon/SKILL.md] }
        let(:kinds) { files.to_h { |file| [file, :skill] } }
        let(:pairs) { files.map { |file| [:skill, file] } }
        let(:got) { run.findings(pairs).map(&:to_s) }
        let(:result) { [run.code, printed(said), printed(warned)] }
        let(:said) { [] }
        let(:warned) { [] }
        let(:found) { {} }
        let(:notes) { [] }
        let(:halted) { false }
        let(:unknown) { false }
        let(:absent) { [] }
        let(:unreadable) { [] }
        let(:wide) { [] }
        let(:memo) { Hash.new { |_, text| text } }
        let(:patterns) { { 'duo' => 5 } }
        let(:stack) { Object.new }
        let(:skills) { Object.new }
        let(:locals) { Object.new }
        let(:template) { Object.new }
        let(:one) { finding(files[0], 1, 'bullet') }
        let(:two) { finding(files[1], 1, 'bullet') }
        let(:out) { shown(one.to_s) }

        before do
          stub(Config::Stack).new('/proj', '/home') { stack }
          stub(Skills).new(stack, '/home') { skills }
          stub(described_class::Template).new('claude', anything) { template }
          stub(Walk).present? { |file| !absent.include?(file) }
          stub(Walk).open? { |file| !unreadable.include?(file) }
          stub(Output::Order).memo { memo }
          stub(Kind).of { |file| kinds[file] }
          stub(described_class::Terminal).say { |text| said << text }
          stub(described_class::Terminal).warn { |text| warned << text }
          stub(stack).notes { notes }
          stub(stack).halted? { halted }
          stub(stack).unknown? { unknown }
          stub(stack).patterns { patterns }
          stub(skills).findings(:skill, anything) { |_, file| answer(file) }
          stub(skills).findings(:agent, anything) { |_, file| answer(file) }
          stub(Lint).new(anything, template) { |file, _| checker(file) }
          stub(locals).new(anything, :local) { |file, _| checker(file) }
          stub(locals).new(anything, :fork) { |file, _| checker(file) }
          stub(locals).new(anything, :plan) { |file, _| checker(file) }
        end

        def finding(file, line, text)
          Output::Finding.new(line, nil, text).at(file)
        end

        def answer(file)
          raise Config::Wide if wide.include?(file)

          found.fetch(file, [])
        end

        def checker(file)
          Object.new.tap { |lint| stub(lint).findings { answer(file) } }
        end

        def no_skill = dont_allow(skills).findings(:skill, anything)

        def printed(lines) = lines.map { |line| "#{line}\n" }.join

        def shown(text) = "#{text}\n"

        it('gives 0 for a clean file') { expect(result).to eq([0, '', '']) }

        context 'with no files' do
          let(:files) { [] }

          it('gives 0 and no output') { expect(result).to eq([0, '', '']) }
        end

        it 'gives the patterns of the stack' do
          expect(run.patterns).to eq(patterns)
        end

        it('tells if the stack halted') { expect(run.halted?).to eq(halted) }

        it('tells if a key is unknown') { expect(run.unknown?).to eq(unknown) }

        context 'with a finding' do
          let(:found) { { files[0] => [one] } }

          it('gives 1 and the finding') { expect(result).to eq([1, out, '']) }
        end

        context 'with findings out of order' do
          let(:files) { %w[moon/SKILL.md mars/SKILL.md] }
          let(:moon) { finding('moon/SKILL.md', 1, 'x') }
          let(:mars) { finding('mars/SKILL.md', 2, 'x') }
          let(:found) { { files[0] => [moon], files[1] => [mars] } }
          let(:want) { [mars, moon].map(&:to_s) }

          it('sorts the findings by file first') { expect(got).to eq(want) }
        end

        context 'with two rules on one line' do
          let(:link) { finding(files[0], 1, 'link') }
          let(:found) { { files[0] => [link, one] } }
          let(:want) { [one, link].map(&:to_s) }

          it('sorts the findings by rule') { expect(got).to eq(want) }
        end

        context 'with a file given twice' do
          let(:files) { %w[mars/SKILL.md mars/SKILL.md] }
          let(:found) { { files[0] => [one] } }
          let(:out) { shown(one.to_s) * 2 }

          it('gives the finding twice') { expect(result).to eq([1, out, '']) }
        end

        context 'with a claude file' do
          let(:files) { %w[CLAUDE.md] }
          let(:kinds) { { 'CLAUDE.md' => :claude } }
          let(:found) { { files[0] => [one] } }

          it 'lints it with the claude lint' do
            expect(result).to eq([1, out, ''])
          end
        end

        context 'with a local file' do
          let(:files) { %w[mars/CLAUDE.local.md] }
          let(:kinds) { { files[0] => :local } }
          let(:found) { { files[0] => [one] } }

          it 'lints it with the local lint' do
            expect(result).to eq([1, out, ''])
          end
        end

        context 'with a plan file' do
          let(:files) { %w[plans/mars/cut.md] }
          let(:kinds) { { files[0] => :plan } }
          let(:found) { { files[0] => [one] } }

          it 'lints it with the local lint' do
            expect(result).to eq([1, out, ''])
          end
        end

        context 'with a fork file' do
          let(:files) { %w[mars/CLAUDE.local.mars.md] }
          let(:kinds) { { files[0] => :fork } }
          let(:found) { { files[0] => [one] } }

          it 'lints it with the fork lint' do
            expect(result).to eq([1, out, ''])
          end
        end

        context 'with an agent file' do
          let(:files) { %w[agents/mars.md] }
          let(:kinds) { { files[0] => :agent } }
          let(:found) { { files[0] => [one] } }

          before { no_skill }

          it('is an agent') { expect(result).to eq([1, out, '']) }
        end

        context 'with a skill and a claude file' do
          let(:files) { %w[mars/SKILL.md mars/CLAUDE.md] }
          let(:kinds) { { files[0] => :skill, files[1] => :claude } }
          let(:found) { { files[0] => [one], files[1] => [two] } }
          let(:out) { shown(two.to_s) + shown(one.to_s) }

          it 'gives both findings in path order' do
            expect(result).to eq([1, out, ''])
          end
        end

        context 'with a skill at any path' do
          let(:files) { %w[notes.md] }
          let(:found) { { 'notes.md' => [one] } }

          it 'checks it as a skill by its slot' do
            expect(got).to eq([one.to_s])
          end
        end

        context 'with a missing file' do
          let(:absent) { [files[0]] }
          let(:notes) { ['note'] }
          let(:found) { { files[1] => [two] } }
          let(:err) { shown("no file #{files[0]}") }

          it 'names the file, lints none' do
            expect(result).to eq([2, '', err])
          end
        end

        context 'with an unreadable file' do
          let(:unreadable) { [files[0]] }
          let(:found) { { files[0] => [one], files[1] => [two] } }
          let(:out) { shown(two.to_s) }
          let(:err) { shown("#{files[0]} cannot be read") }

          it('gives 2, finding, name') { expect(result).to eq([2, out, err]) }
        end

        context 'with a file that is not UTF-8' do
          let(:wide) { [files[0]] }
          let(:found) { { files[0] => [one], files[1] => [two] } }
          let(:out) { shown(two.to_s) }
          let(:err) { shown("#{files[0]} is not UTF-8") }

          it('gives 2, finding, name') { expect(result).to eq([2, out, err]) }
        end

        context 'with a note' do
          let(:notes) { ['.eli.yml does not parse'] }
          let(:err) { shown(notes[0]) }

          it('prints the note on stderr') { expect(result).to eq([0, '', err]) }
        end

        context 'when halted' do
          let(:halted) { true }
          let(:notes) { ['.eli.yml does not parse'] }
          let(:found) { { files[0] => [one] } }
          let(:err) { shown(notes[0]) }

          it 'gives 2, the note and no finding' do
            expect(result).to eq([2, '', err])
          end
        end

        context 'with an unknown key' do
          let(:unknown) { true }

          it('gives 2 and no output') { expect(result).to eq([2, '', '']) }
        end

        context 'with an unknown key and a finding' do
          let(:unknown) { true }
          let(:found) { { files[0] => [one] } }

          it('gives 2 and the finding') { expect(result).to eq([2, out, '']) }
        end

        context 'with an unknown key and an unreadable file' do
          let(:unknown) { true }
          let(:unreadable) { [files[0]] }
          let(:err) { shown("#{files[0]} cannot be read") }

          it 'gives 2 and names the file' do
            expect(result).to eq([2, '', err])
          end
        end

        context 'with a local, a fork and a plan' do
          let(:files) { %w[mars/CLAUDE.local.md mars/fork.md plans/cut.md] }
          let(:kinds) do
            { files[0] => :local, files[1] => :fork, files[2] => :plan }
          end

          before do
            mock(locals).new(files[0], :local) { checker(files[0]) }
            mock(locals).new(files[1], :fork) { checker(files[1]) }
            mock(locals).new(files[2], :plan) { checker(files[2]) }
          end

          it('gives each to the locals by kind') { expect(run.code).to eq(0) }
        end

        context 'with a memo that ignores case' do
          let(:files) { %w[Moon/SKILL.md mars/SKILL.md] }
          let(:memo) { Hash.new { |_, text| text.downcase } }
          let(:found) { { files[0] => [one], files[1] => [two] } }
          let(:want) { [two, one].map(&:to_s) }

          it('sorts the files without case') { expect(got).to eq(want) }
        end
      end
    end
  end
end
