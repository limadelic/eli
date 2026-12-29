module Eli
  module Kinds
    module Local
      module Checks
        RSpec.describe Nodate do
          subject(:check) { described_class.new(rules) }

          let(:rules) { Object.new }
          let(:rule) { '- A ruling has no date.' }
          let(:dated) { 'has a date, cut it' }
          let(:keyed) { 'key has a date, use "- <key>: <words>"' }
          let(:want) { [] }
          let(:mars) { row(2, '- mars: main lane') }
          let(:spells) do
            %w[
              jan january feb february mar march apr april may jun june jul july
              aug august sep sept september oct october nov november
              dec december
            ]
          end

          def row(line, whole, owner: '## Rules', ruled: true)
            found = Object.new
            { line:, whole:, owner:, ruled?: ruled }
              .each { |name, value| stub(found, name).returns(value) }
            found
          end

          def found(*rows)
            check.hits(rows).map { |hit| [hit.line, hit.id, hit.text] }
          end

          def flag(line, text)
            [line, 'local/nodate', text]
          end

          it('gives its rule') { expect(described_class.rule).to eq(rule) }

          context 'with rows of no date' do
            let(:moon) { row(2, '- moon: decide later') }
            let(:saturn) { row(3, '- saturn: march on') }

            it('leaves them') { expect(found(moon, saturn)).to eq(want) }
          end

          context 'with a date after a line separator' do
            let(:kld) { row(3, '- kld: say it on 12 dec') }
            let(:want) { [flag(3, dated)] }

            it('flags it at its line') { expect(found(kld)).to eq(want) }
          end

          context 'with a date in code, a link label and bold' do
            let(:code) { row(2, '- moon: on 12 dec') }
            let(:link) { row(3, '- sol: on 12 dec') }
            let(:bold) { row(4, '- mars: on 12 dec') }
            let(:lines) { found(code, link, bold).map(&:first) }
            let(:want) { [2, 3, 4] }

            it('flags them at the row lines') { expect(lines).to eq(want) }
          end

          context 'with a date split over the line end' do
            let(:shipped) { row(2, '- moon: shipped Dec 21') }
            let(:want) { [flag(2, dated)] }

            it('flags it at the row line') do
              expect(found(shipped)).to eq(want)
            end
          end

          context 'with a key split over the line end' do
            let(:split) { row(2, '- Dec 21: keep it') }
            let(:want) { [flag(2, keyed)] }

            it('flags the key once') { expect(found(split)).to eq(want) }
          end

          context 'with a key with a date' do
            let(:dec_key) { row(3, '- Dec 21 2025: keep it') }
            let(:want) { [flag(3, keyed)] }

            it('flags the key once') { expect(found(dec_key)).to eq(want) }
          end

          context 'with a key with a date and a name' do
            let(:named) { row(3, '- Dec 21 2025, the human: keep it') }
            let(:want) { [flag(3, keyed)] }

            it('flags the key once') { expect(found(named)).to eq(want) }
          end

          context 'with a key with a date and a time' do
            let(:timed) { row(3, '- 2025-12-21 10:30: words') }
            let(:want) { [flag(3, keyed)] }

            it('flags the key once') { expect(found(timed)).to eq(want) }
          end

          context 'with a time in the key and a date in the words' do
            let(:timed) { row(3, '- 2025-12-21 10:30: cut it on 12 dec') }
            let(:want) { [flag(3, keyed), flag(3, dated)] }

            it('flags the key and the words') do
              expect(found(timed)).to eq(want)
            end
          end

          context 'with a date in the key and in the words' do
            let(:dec_key) { row(3, '- Dec 21 2025: cut it on 12 dec') }
            let(:want) { [flag(3, keyed), flag(3, dated)] }

            it('flags the key and the words') do
              expect(found(dec_key)).to eq(want)
            end
          end

          context 'with a date in the key and the name in the words' do
            let(:dec_key) { row(3, '- Dec 21 2025: the human said keep') }
            let(:want) { [flag(3, keyed)] }

            it('flags the key only') { expect(found(dec_key)).to eq(want) }
          end

          context 'with an iso date in the words' do
            let(:iso) { row(2, '- mars: 2026-12-24') }
            let(:want) { [flag(2, dated)] }

            it('flags it at its line') { expect(found(iso)).to eq(want) }
          end

          context 'with a star item' do
            let(:star) { row(3, '* sol: on 12 dec', ruled: false) }

            it('leaves it') { expect(found(mars, star)).to eq(want) }
          end

          context 'with a day of three digits' do
            let(:three) { row(2, '- mars: 123 dec') }

            it('leaves it') { expect(found(three)).to eq(want) }
          end

          context 'with a year of three digits' do
            let(:short) { row(2, '- mars: 126-12-24') }

            it('leaves it') { expect(found(short)).to eq(want) }
          end

          context 'with a month of one digit in an iso date' do
            let(:short) { row(2, '- mars: 2026-1-24') }

            it('leaves it') { expect(found(short)).to eq(want) }
          end

          context 'with a day of one digit in an iso date' do
            let(:short) { row(2, '- mars: 2026-12-2') }

            it('leaves it') { expect(found(short)).to eq(want) }
          end

          context 'with a day suffix on each day' do
            let(:rows) do
              %w[1st 2nd 3rd 4th].each_with_index.map do |day, index|
                row(index + 2, "- mars: #{day} dec")
              end
            end
            let(:want) { (2..5).map { |line| flag(line, dated) } }

            it('flags each day') { expect(found(*rows)).to eq(want) }
          end

          context 'with every month spelling' do
            let(:rows) do
              spells.each_with_index.map do |spell, index|
                row(index + 2, "- mars: 1 #{spell}")
              end
            end
            let(:want) do
              (2..(spells.size + 1)).map { |line| flag(line, dated) }
            end

            it('flags each month') { expect(found(*rows)).to eq(want) }
          end

          context 'with a month and a dot' do
            let(:dot) { row(2, '- mars: dec. 21') }
            let(:want) { [flag(2, dated)] }

            it('flags it at its line') { expect(found(dot)).to eq(want) }
          end

          context 'with a month and no space to the day' do
            let(:glued) { row(2, '- mars: dec21') }

            it('leaves it') { expect(found(glued)).to eq(want) }
          end

          context 'with a month after a letter' do
            let(:run) { row(2, '- mars: rundec 21') }

            it('leaves it') { expect(found(run)).to eq(want) }
          end

          context 'with a letter after the day of a month' do
            let(:letter) { row(2, '- mars: dec 21x') }

            it('leaves it') { expect(found(letter)).to eq(want) }
          end

          context 'with a day after a letter and a month' do
            let(:letter) { row(2, '- mars: x12 dec') }

            it('leaves it') { expect(found(letter)).to eq(want) }
          end

          context 'with a letter after a day and a month' do
            let(:letter) { row(2, '- mars: 12 decx') }

            it('leaves it') { expect(found(letter)).to eq(want) }
          end

          context 'with a day and a month with no space' do
            let(:glued) { row(2, '- mars: 12dec') }

            it('leaves it') { expect(found(glued)).to eq(want) }
          end

          context 'with a date before a capital dotted i' do
            let(:dotted) { row(2, '- mars: 12 DECİ') }
            let(:want) { [flag(2, dated)] }

            it('flags it at its line') { expect(found(dotted)).to eq(want) }
          end
        end
      end
    end
  end
end
