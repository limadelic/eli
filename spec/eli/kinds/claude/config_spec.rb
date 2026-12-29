require_relative '../../../spec_helper'

module Eli
  module Kinds
    module Claude
      RSpec.describe Run do
        subject(:run) do
          described_class.new(['CLAUDE.md'], '/proj', '/home', locals)
        end

        let(:stack) { Object.new }
        let(:template) { Object.new }
        let(:locals) { Object.new }
        let(:checker) { Object.new }
        let(:found) { [] }
        let(:notes) { [] }
        let(:note) { '.eli.yml unknown rule foo' }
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
          stub(Config::Stack).new('/proj', '/home') { stack }
          stub(Skills).new(stack, '/home') { Object.new }
          stub(described_class::Template).new('claude', anything) { template }
          stub(Kind).of('CLAUDE.md') { :claude }
          stub(Walk).present?('CLAUDE.md') { present }
          stub(Walk).open?('CLAUDE.md') { readable }
          stub(Output::Order).memo { Hash.new { |_, text| text } }
          stub(Lint).new('CLAUDE.md', template) { checker }
          stub(checker).findings { wide ? raise(Config::Wide) : found }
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
