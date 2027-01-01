module Eli
  module Claude
    module Local
      module Rules
        RSpec.describe Cap do
          subject(:check) { described_class.new(texts) }

          let(:texts) { Object.new }
          let(:sections) do
            { '## Todo' => { 'max' => 10 }, '## Rules' => { 'max' => 50 } }
          end
          let(:want) { [] }
          let(:rule) { described_class.rule(texts) }
          let(:fifty) { rows('## Rules', 50) }
          let(:fifty_one) { rows('## Rules', 51) }
          let(:todos) { rows('## Todo', 10) }
          let(:eleven) { rows('## Todo', 11) }
          let(:riley) { rows('## Riley', 11) }
          let(:starred) { fifty + [row(52, owner: '## Rules', ruled: false)] }
          let(:star) { todos + [row(12, owner: '## Todo', ruled: false)] }
          let(:bare) { todos + [row(12, owner: '## Todo')] }

          before { stub(texts).bulleted { sections } }

          def row(line, owner:, ruled: true, mark: '-')
            object = Object.new
            { line:, owner:, ruled?: ruled, mark: }
              .each { |name, value| stub(object, name).returns(value) }
            object
          end

          def rows(owner, count)
            Array.new(count) { |index| row(index + 2, owner:) }
          end

          def found(list)
            check.offenses(list).map(&:to_a)
          end

          def flag(line, text)
            [line, 'local/cap', text]
          end

          context 'with fifty-one rules' do
            let(:want) { [flag(52, 'over 50 rules')] }
            let(:got) { found(fifty_one) }

            it('flags the fifty-first rule') { expect(got).to eq(want) }
          end

          context 'with fifty rules' do
            let(:got) { found(fifty) }

            it('leaves fifty rules') { expect(got).to eq(want) }
          end

          context 'with a star row after fifty rules' do
            let(:got) { found(starred) }

            it('leaves a star row out of the rules') { expect(got).to eq(want) }
          end

          context 'with ten todos and a star and a plus row' do
            let(:marked) do
              todos + [
                row(12, owner: '## Todo', mark: '*'),
                row(13, owner: '## Todo', mark: '+')
              ]
            end
            let(:got) { found(marked) }

            it('leaves star and plus rows out of the todos') do
              expect(got).to eq(want)
            end
          end

          context 'with ten todos and a star row' do
            let(:got) { found(star) }

            it('leaves a star row out of the todos') { expect(got).to eq(want) }
          end

          context 'with eleven keyed todos' do
            let(:want) { [flag(12, 'over 10 todos')] }
            let(:got) { found(eleven) }

            it('flags the eleventh keyed todo') { expect(got).to eq(want) }
          end

          context 'with ten todos and a bare dash row' do
            let(:want) { [flag(12, 'over 10 todos')] }
            let(:got) { found(bare) }

            it('counts a bare dash row in the todos') do
              expect(got).to eq(want)
            end
          end

          context 'with ten todos' do
            let(:got) { found(todos) }

            it('leaves ten todos') { expect(got).to eq(want) }
          end

          context 'with eleven rows in riley' do
            let(:got) { found(riley) }

            it('leaves eleven rows in riley') { expect(got).to eq(want) }
          end

          context 'with two regions of different max' do
            let(:sections) do
              { '## Todo' => { 'max' => 10 }, '## Rules' => { 'max' => 50 } }
            end
            let(:want) do
              '- Todo has 10 rows or fewer. Rules has 50 rows or fewer.'
            end

            it('gives each its own sentence') { expect(rule).to eq(want) }
          end

          context 'with three regions of one max' do
            let(:sections) do
              {
                '## Todo' => { 'max' => 10 },
                '## Plans' => { 'max' => 10 },
                '## Cards' => { 'max' => 10 }
              }
            end
            let(:want) { '- Todo, Plans and Cards have 10 rows or fewer.' }

            it('joins them in one sentence') { expect(rule).to eq(want) }
          end

          context 'with three regions of three maxes' do
            let(:sections) do
              {
                '## Todo' => { 'max' => 10 },
                '## Rules' => { 'max' => 50 },
                '## Plans' => { 'max' => 5 }
              }
            end
            let(:want) do
              '- Todo has 10 rows or fewer. Rules has 50 rows or fewer. ' \
                'Plans has 5 rows or fewer.'
            end

            it('gives each max its own sentence') { expect(rule).to eq(want) }
          end

          context 'with one region' do
            let(:sections) { { '## Rules' => { 'max' => 50 } } }
            let(:want) { '- Rules has 50 rows or fewer.' }

            it('reads well alone') { expect(rule).to eq(want) }
          end

          context 'with a section that has no max' do
            let(:sections) { { '## Todo' => { 'mark' => '-' } } }
            let(:got) { found(eleven) }

            it('leaves the todos of it') { expect(got).to eq(want) }
          end
        end
      end
    end
  end
end
