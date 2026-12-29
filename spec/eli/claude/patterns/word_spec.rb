require_relative '../../../spec_helper'

module Eli
  module Claude
    module Patterns
      RSpec.describe Word do
        subject(:checked) do
          described_class.new(name, folders, '/proj', '/home')
        end

        let(:name) { 'idol' }
        let(:folders) { %w[moon sun] }
        let(:rows) { [[:claude, 'CLAUDE.md']] }
        let(:patterns) { { 'duo' => 5 } }
        let(:usage) { [] }
        let(:found) { {} }
        let(:pairs) do
          folders.flat_map { |path| found.dig(path, :files) || [] }
        end
        let(:findings) { [] }
        let(:notes) { [] }
        let(:halted) { false }
        let(:unknown) { false }
        let(:wide) { [] }
        let(:want) { [0, '', ''] }
        let(:said) { [] }
        let(:warned) { [] }
        let(:result) { [checked.code, printed(said), printed(warned)] }

        before do
          stub(Usage).new(name, folders) { fake(lines: usage) }
          stub(Run)
            .new([], '/proj', '/home', Kinds::Local::Lint) do
            run_obj
          end
          stub(Table).of(name, patterns) { rows }
          stub(described_class::Terminal).say { |text| said << text }
          stub(described_class::Terminal).warn { |text| warned << text }
          folders.each do |path|
            stub(Folder).new(name, path, rows, '/home') { folder(path) }
          end
        end

        def printed(lines) = lines.map { |line| "#{line}\n" }.join

        def fake(answers)
          obj = Object.new
          answers.each { |meth, value| stub(obj).__send__(meth) { value } }
          obj
        end

        def folder(path)
          fake(
            { lines: [], locked: [], files: [] }.merge(found.fetch(path, {}))
          )
        end

        def run_obj
          obj = fake(patterns:, wide:, 'halted?': halted, 'unknown?': unknown)
          stub(obj).findings(pairs) { findings }
          stub(obj).warn_notes { warned.concat(notes) }
          obj
        end

        def finding(file)
          Output::Finding.new(1, nil, 'is wrong').at(file)
        end

        it('gives 0 for clean folders') { expect(result).to eq(want) }

        context 'with a bad usage' do
          let(:usage) { ['usage: idol needs a folder'] }
          let(:want) { [1, '', "usage: idol needs a folder\n"] }

          it('refuses it') { expect(result).to eq(want) }
        end

        context 'with a control character in a bad usage' do
          let(:usage) { ["usage: idol needs a\x07"] }
          let(:want) { [1, '', "usage: idol needs a\x07\n"] }

          it('gives Terminal the raw usage line') { expect(result).to eq(want) }
        end

        context 'with a note' do
          let(:notes) { ['note'] }
          let(:want) { [0, '', "note\n"] }

          it('warns the note') { expect(result).to eq(want) }
        end

        context 'with a halted run' do
          let(:halted) { true }
          let(:found) { { 'moon' => { lines: ['moon has no file a'] } } }
          let(:want) { [2, '', ''] }

          it('gives 2 and no lines') { expect(result).to eq(want) }
        end

        context 'with an unknown rule' do
          let(:unknown) { true }
          let(:found) { { 'moon' => { lines: ['moon has no file a'] } } }
          let(:want) { [2, "moon has no file a\n", ''] }

          it('gives 2 and the lines') { expect(result).to eq(want) }
        end

        context 'with the lines of two folders' do
          let(:found) do
            {
              'moon' => { lines: ['moon has no file a'] },
              'sun' => { lines: ['sun has no file b'] }
            }
          end
          let(:want) { [1, "moon has no file a\nsun has no file b\n", ''] }

          it('gives 1 and the lines in order') { expect(result).to eq(want) }
        end

        context 'with a control character in a line' do
          let(:found) { { 'moon' => { lines: ["moon has no file a\x07"] } } }
          let(:want) { [1, "moon has no file a\x07\n", ''] }

          it('gives Terminal the raw line') { expect(result).to eq(want) }
        end

        context 'with a finding after the lines' do
          let(:found) do
            {
              'moon' => {
                lines: ['moon has no file a'],
                files: [[:claude, 'disk/x', 'moon/CLAUDE.md']]
              }
            }
          end
          let(:findings) { [finding('disk/x')] }
          let(:want) do
            [1, "moon has no file a\nmoon/CLAUDE.md:1 is wrong\n", '']
          end

          it('gives the finding after the lines') { expect(result).to eq(want) }
        end

        context 'with the findings of two folders' do
          let(:found) do
            {
              'moon' => {
                lines: ['moon has no file a'],
                files: [[:claude, 'disk/a', 'moon/CLAUDE.md']]
              },
              'sun' => {
                lines: ['sun has no file b'],
                files: [[:claude, 'disk/b', 'sun/CLAUDE.md']]
              }
            }
          end
          let(:findings) { [finding('disk/a'), finding('disk/b')] }
          let(:want) do
            [
              1,
              "moon has no file a\nsun has no file b\n" \
              "moon/CLAUDE.md:1 is wrong\nsun/CLAUDE.md:1 is wrong\n",
              ''
            ]
          end

          it('gives the findings after the lines of both') do
            expect(result).to eq(want)
          end
        end

        context 'with a finding in a folder as typed' do
          let(:folders) { %w[./moon] }
          let(:found) do
            { './moon' => { files: [[:claude, 'disk/x', './moon/CLAUDE.md']] } }
          end
          let(:findings) { [finding('disk/x')] }
          let(:want) { [1, "./moon/CLAUDE.md:1 is wrong\n", ''] }

          it('labels the finding as typed') { expect(result).to eq(want) }
        end

        context 'with a locked path' do
          let(:found) { { 'moon' => { locked: ['moon/CLAUDE.local.md'] } } }
          let(:want) { [2, '', "moon/CLAUDE.local.md cannot be read\n"] }

          it('refuses it') { expect(result).to eq(want) }
        end

        context 'with a control character in a locked path' do
          let(:found) { { 'moon' => { locked: ["moon/a\x07.md"] } } }
          let(:want) { [2, '', "moon/a\x07.md cannot be read\n"] }

          it('gives Terminal the raw locked path') do
            expect(result).to eq(want)
          end
        end

        context 'with a wide file' do
          let(:wide) { ['moon/CLAUDE.md'] }
          let(:want) { [2, '', "moon/CLAUDE.md is not UTF-8\n"] }

          it('refuses it') { expect(result).to eq(want) }
        end

        context 'with a locked path and a wide file' do
          let(:found) { { 'moon' => { locked: ['moon/a'] } } }
          let(:wide) { ['moon/b'] }
          let(:want) { [2, '', "moon/a cannot be read\nmoon/b is not UTF-8\n"] }

          it('prints locked paths before wide ones') do
            expect(result).to eq(want)
          end
        end
      end
    end
  end
end
