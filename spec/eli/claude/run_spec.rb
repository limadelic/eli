require_relative '../../spec_helper'

module Eli
  module Claude
    RSpec.describe Run do
      subject(:run) { described_class.new(paths, '/proj', '/home', locals) }

      let(:paths) { %w[mars/SKILL.md moon/SKILL.md] }
      let(:files) { paths.to_h { |path| [path, :skill] } }
      let(:pairs) { paths.map { |path| [:skill, path] } }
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
      let(:one) { finding(paths[0], 1, 'bullet') }
      let(:two) { finding(paths[1], 1, 'bullet') }
      let(:out) { shown(one.to_s) }

      before do
        stub(Config::Layers::Stack).new('/proj', '/home') { stack }
        stub(Agent::Skills).new(stack, '/home') { skills }
        stub(described_class::Template).new(Run::PATH, anything) { template }
        stub(Md::Walk).present? { |path| !absent.include?(path) }
        stub(Md::Walk).open? { |path| !unreadable.include?(path) }
        stub(Output::Order).memo { memo }
        stub(Path).file { |path| files[path] }
        stub(described_class::Terminal).say { |text| said << text }
        stub(described_class::Terminal).warn { |text| warned << text }
        stub(stack).notes { notes }
        stub(stack).halted? { halted }
        stub(stack).unknown? { unknown }
        stub(stack).patterns { patterns }
        stub(skills).findings(:skill, anything) { |_, path| answer(path) }
        stub(skills).findings(:agent, anything) { |_, path| answer(path) }
        stub(Project::Lint).new(anything, template) { |f, _| checker(f) }
        stub(locals).new(anything, :local) { |path, _| checker(path) }
        stub(locals).new(anything, :fork) { |path, _| checker(path) }
        stub(locals).new(anything, :plan) { |path, _| checker(path) }
      end

      def finding(path, line, text)
        Output::Finding.new(line, nil, text).at(path)
      end

      def answer(path)
        raise Config::Utf16 if wide.include?(path)

        found.fetch(path, [])
      end

      def checker(path)
        Object.new.tap { |lint| stub(lint).findings { answer(path) } }
      end

      def no_skill = dont_allow(skills).findings(:skill, anything)

      def printed(lines) = lines.map { |line| "#{line}\n" }.join

      def shown(text) = "#{text}\n"

      it('gives 0 for a clean file') { expect(result).to eq([0, '', '']) }

      context 'with no files' do
        let(:paths) { [] }

        it('gives 0 and no output') { expect(result).to eq([0, '', '']) }
      end

      it 'gives the patterns of the stack' do
        expect(run.patterns).to eq(patterns)
      end

      it('tells if the stack halted') { expect(run.halted?).to eq(halted) }

      it('tells if a key is unknown') { expect(run.unknown?).to eq(unknown) }

      context 'with a finding' do
        let(:found) { { paths[0] => [one] } }

        it('gives 1 and the finding') { expect(result).to eq([1, out, '']) }
      end

      context 'with findings out of order' do
        let(:paths) { %w[moon/SKILL.md mars/SKILL.md] }
        let(:moon) { finding('moon/SKILL.md', 1, 'x') }
        let(:mars) { finding('mars/SKILL.md', 2, 'x') }
        let(:found) { { paths[0] => [moon], paths[1] => [mars] } }
        let(:want) { [mars, moon].map(&:to_s) }

        it('sorts the findings by file first') { expect(got).to eq(want) }
      end

      context 'with two rules on one line' do
        let(:link) { finding(paths[0], 1, 'link') }
        let(:found) { { paths[0] => [link, one] } }
        let(:want) { [one, link].map(&:to_s) }

        it('sorts the findings by rule') { expect(got).to eq(want) }
      end

      context 'with a file given twice' do
        let(:paths) { %w[mars/SKILL.md mars/SKILL.md] }
        let(:found) { { paths[0] => [one] } }
        let(:out) { shown(one.to_s) * 2 }

        it('gives the finding twice') { expect(result).to eq([1, out, '']) }
      end

      context 'with a claude file' do
        let(:paths) { %w[CLAUDE.md] }
        let(:files) { { 'CLAUDE.md' => :claude } }
        let(:found) { { paths[0] => [one] } }

        it 'lints it with the claude lint' do
          expect(result).to eq([1, out, ''])
        end
      end

      context 'with a local file' do
        let(:paths) { %w[mars/CLAUDE.local.md] }
        let(:files) { { paths[0] => :local } }
        let(:found) { { paths[0] => [one] } }

        it 'lints it with the local lint' do
          expect(result).to eq([1, out, ''])
        end
      end

      context 'with a plan file' do
        let(:paths) { %w[plans/mars/cut.md] }
        let(:files) { { paths[0] => :plan } }
        let(:found) { { paths[0] => [one] } }

        it 'lints it with the local lint' do
          expect(result).to eq([1, out, ''])
        end
      end

      context 'with a fork file' do
        let(:paths) { %w[mars/CLAUDE.local.mars.md] }
        let(:files) { { paths[0] => :fork } }
        let(:found) { { paths[0] => [one] } }

        it 'lints it with the fork lint' do
          expect(result).to eq([1, out, ''])
        end
      end

      context 'with an agent file' do
        let(:paths) { %w[agents/mars.md] }
        let(:files) { { paths[0] => :agent } }
        let(:found) { { paths[0] => [one] } }

        before { no_skill }

        it('is an agent') { expect(result).to eq([1, out, '']) }
      end

      context 'with a skill and a claude file' do
        let(:paths) { %w[mars/SKILL.md mars/CLAUDE.md] }
        let(:files) { { paths[0] => :skill, paths[1] => :claude } }
        let(:found) { { paths[0] => [one], paths[1] => [two] } }
        let(:out) { shown(two.to_s) + shown(one.to_s) }

        it 'gives both findings in path order' do
          expect(result).to eq([1, out, ''])
        end
      end

      context 'with a skill at any path' do
        let(:paths) { %w[notes.md] }
        let(:found) { { 'notes.md' => [one] } }

        it 'checks it as a skill by its slot' do
          expect(got).to eq([one.to_s])
        end
      end

      context 'with a missing file' do
        let(:absent) { [paths[0]] }
        let(:notes) { ['note'] }
        let(:found) { { paths[1] => [two] } }
        let(:err) { shown("no file #{paths[0]}") }

        it 'names the file, lints none' do
          expect(result).to eq([2, '', err])
        end
      end

      context 'with an unreadable file' do
        let(:unreadable) { [paths[0]] }
        let(:found) { { paths[0] => [one], paths[1] => [two] } }
        let(:out) { shown(two.to_s) }
        let(:err) { shown("#{paths[0]} cannot be read") }

        it('gives 2, finding, name') { expect(result).to eq([2, out, err]) }
      end

      context 'with a file that is not UTF-8' do
        let(:wide) { [paths[0]] }
        let(:found) { { paths[0] => [one], paths[1] => [two] } }
        let(:out) { shown(two.to_s) }
        let(:err) { shown("#{paths[0]} is not UTF-8") }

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
        let(:found) { { paths[0] => [one] } }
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
        let(:found) { { paths[0] => [one] } }

        it('gives 2 and the finding') { expect(result).to eq([2, out, '']) }
      end

      context 'with an unknown key and an unreadable file' do
        let(:unknown) { true }
        let(:unreadable) { [paths[0]] }
        let(:err) { shown("#{paths[0]} cannot be read") }

        it 'gives 2 and names the file' do
          expect(result).to eq([2, '', err])
        end
      end

      context 'with a local, a fork and a plan' do
        let(:paths) { %w[mars/CLAUDE.local.md mars/fork.md plans/cut.md] }
        let(:files) do
          { paths[0] => :local, paths[1] => :fork, paths[2] => :plan }
        end

        before do
          mock(locals).new(paths[0], :local) { checker(paths[0]) }
          mock(locals).new(paths[1], :fork) { checker(paths[1]) }
          mock(locals).new(paths[2], :plan) { checker(paths[2]) }
        end

        it('gives each to the locals by file') { expect(run.code).to eq(0) }
      end

      context 'with a memo that ignores case' do
        let(:paths) { %w[Moon/SKILL.md mars/SKILL.md] }
        let(:memo) { Hash.new { |_, text| text.downcase } }
        let(:found) { { paths[0] => [one], paths[1] => [two] } }
        let(:want) { [two, one].map(&:to_s) }

        it('sorts the files without case') { expect(got).to eq(want) }
      end

      context 'config' do
        subject(:run) do
          described_class.new(['CLAUDE.md'], '/proj', '/home', locals)
        end

        let(:stack) { Object.new }
        let(:template) { Object.new }
        let(:locals) { Object.new }
        let(:checker) { Object.new }
        let(:found) { [] }
        let(:notes) { [] }
        let(:note) { '.eli.yml unknown key foo' }
        let(:halted) { false }
        let(:unknown) { false }
        let(:present) { true }
        let(:readable) { true }
        let(:wide) { false }
        let(:finding) { Output::Finding.new(1, nil, 'bullet * must be -') }
        let(:bullet) { finding.at('CLAUDE.md') }
        let(:said) { [] }
        let(:warned) { [] }
        let(:result) { [run.code, printed(said), printed(warned)] }

        before do
          stub(Config::Layers::Stack).new('/proj', '/home') { stack }
          stub(Agent::Skills).new(stack, '/home') { Object.new }
          stub(described_class::Template).new(Run::PATH, anything) { template }
          stub(Path).file('CLAUDE.md') { :claude }
          stub(Md::Walk).present?('CLAUDE.md') { present }
          stub(Md::Walk).open?('CLAUDE.md') { readable }
          stub(Output::Order).memo { Hash.new { |_, text| text } }
          stub(Project::Lint).new('CLAUDE.md', template) { checker }
          stub(checker).findings { wide ? raise(Config::Utf16) : found }
          stub(stack).notes { notes }
          stub(stack).halted? { halted }
          stub(stack).unknown? { unknown }
          stub(described_class::Terminal).say { |text| said << text }
          stub(described_class::Terminal).warn { |text| warned << text }
        end

        def printed(lines) = lines.map { |line| row(line) }.join

        def row(text) = "#{text}\n"

        it 'gives 0 for a clean CLAUDE.md' do
          expect(result).to eq([0, '', ''])
        end

        context 'with a bullet and an unknown key' do
          let(:found) { [bullet] }
          let(:unknown) { true }
          let(:notes) { [note] }
          let(:want) { [2, row(bullet), row(note)] }

          it('exits 2 and shows the bullet') { expect(result).to eq(want) }

          it('names the key on stderr') { expect(result.last).to eq(row(note)) }
        end

        context 'with an invalid value' do
          let(:found) { [bullet] }
          let(:halted) { true }
          let(:notes) { ['.eli.yml bullet: invalid value "x"'] }
          let(:want) { [2, '', row(notes[0])] }

          it('halts and does not lint') { expect(result).to eq(want) }
        end

        context 'with bullet and sections in the config' do
          before { dont_allow(stack).merged }

          it 'does not apply it to a CLAUDE.md' do
            expect(result).to eq([0, '', ''])
          end
        end

        context 'with patterns in the config' do
          let(:found) { [bullet] }
          before { dont_allow(stack).patterns }

          it 'keeps the template mark' do
            expect(result).to eq([1, row(bullet), ''])
          end
        end

        context 'with a missing CLAUDE.md' do
          let(:present) { false }
          let(:want) { [2, '', row('no file CLAUDE.md')] }

          it('names the file and lints none') { expect(result).to eq(want) }
        end

        context 'with an unreadable CLAUDE.md' do
          let(:found) { [bullet] }
          let(:readable) { false }
          let(:want) { [2, '', row('CLAUDE.md cannot be read')] }

          it('gives 2 and names the file') { expect(result).to eq(want) }
        end

        context 'with a file that is not UTF-8' do
          let(:wide) { true }
          let(:want) { [2, '', row('CLAUDE.md is not UTF-8')] }

          it('gives 2 and names the file') { expect(result).to eq(want) }
        end
      end
    end
  end
end
