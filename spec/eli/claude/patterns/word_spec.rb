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

        def locked(path)
          stub(Config::Disk).unread(path, path) do
            "#{path} cannot be read, check its permissions"
          end
        end

        before do
          stub(Usage).new(name, folders) { fake(lines: usage) }
          stub(Checker)
            .new('/proj', '/home', Local::Files::Lint) do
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
          answer = Object.new
          answers.each { |meth, value| stub(answer).__send__(meth) { value } }
          answer
        end

        def folder(path)
          fake(
            { lines: [], locked: [], files: [] }.merge(found.fetch(path, {}))
          )
        end

        def run_obj
          answer = fake(
            patterns:, wide:, 'halted?': halted, 'unknown?': unknown
          )
          stub(answer).findings(pairs) { findings }
          stub(answer).warn_notes { warned.concat(notes) }
          answer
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

        context 'with an unknown key' do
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

        context 'with fork' do
          let(:name) { 'fork' }
          let(:folders) { %w[moon] }

          before do
            stub(Forks).new(name, 'moon', rows, '/home') { folder('moon') }
          end

          context 'with a folder that has no fork file' do
            let(:want) { [0, '', "nothing to check in moon\n"] }

            it('names the folder') { expect(result).to eq(want) }
          end

          context 'with a fork file' do
            let(:found) do
              { 'moon' => { files: [[:fork, 'disk/a', 'moon/a.md']] } }
            end

            it('names nothing') { expect(result).to eq([0, '', '']) }
          end

          context 'with a line' do
            let(:found) do
              { 'moon' => { lines: ['moon fork/local has no file a'] } }
            end
            let(:want) { [1, "moon fork/local has no file a\n", ''] }

            it('gives the line without a name') { expect(result).to eq(want) }
          end
        end

        context 'with a locked path' do
          let(:found) { { 'moon' => { locked: ['moon/CLAUDE.local.md'] } } }
          let(:want) do
            [
              2, '', "moon/CLAUDE.local.md cannot be read, " \
                     "check its permissions\n"
            ]
          end

          before { locked('moon/CLAUDE.local.md') }

          it('refuses it') { expect(result).to eq(want) }
        end

        context 'with a control character in a locked path' do
          let(:found) { { 'moon' => { locked: ["moon/a\x07.md"] } } }
          let(:want) do
            [
              2, '', "moon/a\x07.md cannot be read, " \
                     "check its permissions\n"
            ]
          end

          before { locked("moon/a\x07.md") }

          it('gives Terminal the raw locked path') do
            expect(result).to eq(want)
          end
        end

        context 'with a wide file' do
          let(:wide) { ['moon/CLAUDE.md'] }
          let(:want) do
            [2, '', "moon/CLAUDE.md is not UTF-8, save it as UTF-8\n"]
          end

          it('refuses it') { expect(result).to eq(want) }
        end

        context 'with a locked path and a wide file' do
          let(:found) { { 'moon' => { locked: ['moon/a'] } } }
          let(:wide) { ['moon/b'] }
          let(:want) do
            [
              2, '', "moon/a cannot be read, check its permissions\n" \
                     "moon/b is not UTF-8, save it as UTF-8\n"
            ]
          end

          before { locked('moon/a') }

          it('prints locked paths before wide ones') do
            expect(result).to eq(want)
          end
        end

        context 'forked' do
          let(:local) { [[:local, 'CLAUDE.local.{name}.md']].freeze }
          let(:said) { [] }
          let(:warned) { [] }

          before do
            stub(described_class::Terminal).say { |text| said << text }
            stub(described_class::Terminal).warn { |text| warned << text }
            stub(Table).of('fork', [:pat]) { local }
            stub(Table).of('solo', [:pat]) { [[:claude, 'CLAUDE.md']] }
            locked('ice/CLAUDE.local.md')
            locked('fog/CLAUDE.local.md')
            locked('locked/CLAUDE.local.md')
            locked('both/a')
            locked("ctl2/a\x07.md")
            bad([], ['usage: fork needs a folder'])
            bad(%w[ctl3], ["usage: fork needs a\x07"])
            state('clean')
            usage(%w[moon sun])
            folder('moon', lines: ['moon has no file a'])
            folder('sun', lines: ['sun has no file b'])
            run('/moon')
            usage(%w[ice fog])
            folder('ice', locked: ['ice/CLAUDE.local.md'])
            folder('fog', locked: ['fog/CLAUDE.local.md'])
            run('/ice')
            usage(%w[hits more])
            folder(
              'hits', lines: ['hits has no file a'],
              files: [[:fork, 'disk/x', 'shown/a.md']]
            )
            folder('more', files: [[:fork, 'disk/y', 'shown/b.md']])
            run(
              '/hits',
              pairs: [
                [:fork, 'disk/x', 'shown/a.md'],
                [:fork, 'disk/y', 'shown/b.md']
        ],
              findings: [
                finding('disk/x', 'shown/a.md'), finding('disk/y', 'shown/b.md')
              ]
            )
            state('halt', run: { halted?: true }, lines: ['halt has no file a'])
            state(
              'unknown', run: { unknown?: true },
              lines: ['unknown has no file a']
            )
            state('locked', locked: ['locked/CLAUDE.local.md'])
            state('wide', run: { wide: ['wide/CLAUDE.md'] })
            state('both', locked: ['both/a'], run: { wide: ['both/b'] })
            state('ctl', lines: ["ctl has no file a\x07"])
            state('ctl2', locked: ["ctl2/a\x07.md"])
            state(
              'notes', run: { note: 'note' },
              lines: ['notes has no file a']
            )
            usage(%w[solo], [], 'solo')
            folder(
              'solo', word: 'solo', rows: [[:claude, 'CLAUDE.md']],
              lines: ['solo has no file CLAUDE.md']
            )
            run('/solo')
          end

          {
            'refuses a bad usage' =>
              [[], [1, '', "usage: fork needs a folder\n"]],
            'finds nothing' => [
              %w[clean], [0, '', "nothing to check in clean\n"]
            ],
            'prints the lines of two folders in order' => [
              %w[moon sun], [1, "moon has no file a\nsun has no file b\n", '']
            ],
            'names the locked paths of two folders' => [
              %w[ice fog],
              [
                2, '',
                "ice/CLAUDE.local.md cannot be read, check its permissions\n" \
                "fog/CLAUDE.local.md cannot be read, check its permissions\n"
              ]
            ],
            'prints the findings of two folders after all the missing lines' =>
              [
                %w[hits more],
                [
                  1, "hits has no file a\n" \
                    "shown/a.md:1 is wrong\nshown/b.md:1 is wrong\n",
                  ''
                ]
              ],
            'gives 2 for a halted run with no lines' => [%w[halt], [2, '', '']],
            'gives 2 and prints the lines for an unknown key' => [
              %w[unknown], [2, "unknown has no file a\n", '']
            ],
            'refuses a locked path' => [
              %w[locked], [
                2, '', "locked/CLAUDE.local.md cannot be read, " \
                       "check its permissions\n"
              ]
            ],
            'refuses a file that is not UTF-8' => [
              %w[wide], [
                2, '', "wide/CLAUDE.md is not UTF-8, save it as UTF-8\n"
              ]
            ],
            'prints locked paths before wide ones' => [
              %w[both], [
                2, '', "both/a cannot be read, check its permissions\n" \
                       "both/b is not UTF-8, save it as UTF-8\n"
              ]
            ],
            'gives Terminal the raw line' => [
              %w[ctl], [1, "ctl has no file a\x07\n", '']
            ],
            'gives Terminal the raw locked path' => [
              %w[ctl2], [
                2, '', "ctl2/a\x07.md cannot be read, " \
                       "check its permissions\n"
              ]
            ],
            'gives Terminal the raw usage line' => [
              %w[ctl3], [1, '', "usage: fork needs a\x07\n"]
            ],
            'prints the notes of the run' => [
              %w[notes], [1, "notes has no file a\n", "note\n"]
            ]
          }.each do |title, (folders, expected)|
            it(title) do
              expect(word("/#{folders.first}", folders)).to eq(expected)
            end
          end

          let(:wanted) { [1, "solo has no file CLAUDE.md\n", ''] }
          it 'takes Folder for a word that is not fork' do
            expect(word('/solo', %w[solo], 'solo')).to eq(wanted)
          end

          def word(dir, folders, name = 'fork')
            code = described_class.new(name, folders, dir, '/h').code
            [code, printed(said), printed(warned)]
          end

          def printed(lines) = lines.map { |line| "#{line}\n" }.join

          def fake(answers)
            answer = Object.new
            answers.each { |name, value| stub(answer).__send__(name) { value } }
            answer
          end

          def usage(folders, lines = [], word = 'fork')
            answer = fake(lines:)
            stub(Usage).new(word, folders) { answer }
          end

          def bad(folders, lines)
            usage(folders, lines)
            folders.each { |name| folder(name) }
            run("/#{folders.first}", note: 'note')
          end

          def state(name, run: {}, **answers)
            usage([name])
            folder(name, **answers)
            run("/#{name}", pairs: answers.fetch(:files, []), **run)
          end

          def run(dir, pairs: [], findings: [], note: nil, **answers)
            answer = fake(
              patterns: [:pat], wide: [], halted?: false,
              unknown?: false, **answers
            )
            stub(answer).findings(pairs) { findings }
            stub(answer).warn_notes { warned << note if note }
            stub(Checker).new(dir, '/h', Local::Files::Lint) { answer }
          end

          def folder(name, word: 'fork', rows: local, **answers)
            answer = fake({ lines: [], locked: [], files: [] }.merge(answers))
            stub(Forks).new(word, name, rows, '/h') { answer }
            stub(Folder).new(word, name, rows, '/h') { answer }
          end

          def finding(disk, label)
            text = fake(to_s: "#{label}:1 is wrong")
            answer = fake(file: disk)
            stub(answer).at(label) { text }
            answer
          end
        end
      end
    end
  end
end
