require_relative '../../../spec_helper'

module Eli
  module Claude
    module Patterns
      RSpec.describe Word do
        let(:local) { [[:local, 'CLAUDE.local.{name}.md']].freeze }
        let(:said) { [] }
        let(:warned) { [] }

        before do
          stub(described_class::Terminal).say { |text| said << text }
          stub(described_class::Terminal).warn { |text| warned << text }
          stub(Table).of('fork', [:pat]) { local }
          stub(Table).of('solo', [:pat]) { [[:claude, 'CLAUDE.md']] }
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
            'unknown', run: { unknown?: true }, lines: ['unknown has no file a']
          )
          state('locked', locked: ['locked/CLAUDE.local.md'])
          state('wide', run: { wide: ['wide/CLAUDE.md'] })
          state('both', locked: ['both/a'], run: { wide: ['both/b'] })
          state('ctl', lines: ["ctl has no file a\x07"])
          state('ctl2', locked: ["ctl2/a\x07.md"])
          state('notes', run: { note: 'note' }, lines: ['notes has no file a'])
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
          'finds nothing' => [%w[clean], [0, '', '']],
          'prints the lines of two folders in order' => [
            %w[moon sun], [1, "moon has no file a\nsun has no file b\n", '']
          ],
          'names the locked paths of two folders' => [
            %w[ice fog],
            [
              2, '',
              "ice/CLAUDE.local.md cannot be read\n" \
              "fog/CLAUDE.local.md cannot be read\n"
            ]
          ],
          'prints the findings of two folders after all the missing lines' => [
            %w[hits more],
            [
              1, "hits has no file a\n" \
                "shown/a.md:1 is wrong\nshown/b.md:1 is wrong\n",
              ''
            ]
          ],
          'gives 2 for a halted run with no lines' => [%w[halt], [2, '', '']],
          'gives 2 and prints the lines for an unknown rule' => [
            %w[unknown], [2, "unknown has no file a\n", '']
          ],
          'refuses a locked path' => [
            %w[locked], [2, '', "locked/CLAUDE.local.md cannot be read\n"]
          ],
          'refuses a file that is not UTF-8' => [
            %w[wide], [2, '', "wide/CLAUDE.md is not UTF-8\n"]
          ],
          'prints locked paths before wide ones' => [
            %w[both], [2, '', "both/a cannot be read\nboth/b is not UTF-8\n"]
          ],
          'gives Terminal the raw line' => [
            %w[ctl], [1, "ctl has no file a\x07\n", '']
          ],
          'gives Terminal the raw locked path' => [
            %w[ctl2], [2, '', "ctl2/a\x07.md cannot be read\n"]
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
          obj = Object.new
          answers.each { |name, value| stub(obj).__send__(name) { value } }
          obj
        end

        def usage(folders, lines = [], word = 'fork')
          obj = fake(lines:)
          stub(Usage).new(word, folders) { obj }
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
          obj = fake(
            patterns: [:pat], wide: [], halted?: false,
            unknown?: false, **answers
          )
          stub(obj).findings(pairs) { findings }
          stub(obj).warn_notes { warned << note if note }
          stub(Run).new([], dir, '/h', Kinds::Local::Lint) { obj }
        end

        def folder(name, word: 'fork', rows: local, **answers)
          obj = fake({ lines: [], locked: [], files: [] }.merge(answers))
          stub(Forks).new(word, name, rows, '/h') { obj }
          stub(Folder).new(word, name, rows, '/h') { obj }
        end

        def finding(disk, label)
          text = fake(to_s: "#{label}:1 is wrong")
          obj = fake(file: disk)
          stub(obj).at(label) { text }
          obj
        end
      end
    end
  end
end
