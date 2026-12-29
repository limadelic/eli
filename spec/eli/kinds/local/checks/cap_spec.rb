module Eli
  module Kinds
    module Local
      module Checks
        RSpec.describe Cap do
          subject(:check) { described_class.new(rules) }

          let(:rules) { Object.new }
          let(:sections) do
            { '## Todo' => { 'max' => 10 }, '## Rules' => { 'max' => 50 } }
          end
          let(:want) { [] }
          let(:fifty) { rows('## Rules', 50) }
          let(:fifty_one) { rows('## Rules', 51) }
          let(:todos) { rows('## Todo', 10) }
          let(:eleven) { rows('## Todo', 11) }
          let(:riley) { rows('## Riley', 11) }
          let(:starred) { fifty + [row(52, owner: '## Rules', ruled: false)] }
          let(:star) { todos + [row(12, owner: '## Todo', ruled: false)] }
          let(:bare) { todos + [row(12, owner: '## Todo')] }

          before { stub(rules).bulleted { sections } }

          def row(line, owner:, ruled: true)
            object = Object.new
            { line:, owner:, ruled?: ruled }
              .each { |name, value| stub(object, name).returns(value) }
            object
          end

          def rows(owner, count)
            Array.new(count) { |index| row(index + 2, owner:) }
          end

          def found(list)
            check.hits(list).map { |hit| [hit.line, hit.id, hit.text] }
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
