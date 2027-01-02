require_relative '../../../support/blocks'

module Eli
  module Claude
    module Local
      RSpec.describe Rows do
        include_context 'with blocks'

        subject(:rows) do
          stub(blocks_class).new(lines) { blocks }
          described_class.new(text)
        end

        let(:text) { "# mars\n\n- moon\n- sol\n" }
        let(:lines) { text.split("\n", -1) }
        let(:nodes) { [heading, extra, moon, sol] }
        let(:blocks) { Object.new.tap { |block| stub(block).nodes { nodes } } }
        let(:got) { rows.to_a.map { |row| [row.line, row.text] } }
        let(:extra_kind) { :para }
        let(:moon_kids) { [moon_words] }
        let(:moon_plain) { 'moon' }
        let(:heading) { Object.new }
        let(:extra) { Object.new }
        let(:moon) { Object.new }
        let(:sol) { Object.new }
        let(:moon_words) { Object.new }
        let(:sol_words) { Object.new }

        before do
          stub(heading).kind { :heading }
          stub(heading).label { '# mars' }
          stub(heading).shown { '# mars' }
          stub(heading).line { 1 }
          stub(extra).kind { extra_kind }
          stub(extra).line { 2 }
          stub(moon).kind { :item }
          stub(moon).line { 3 }
          stub(moon).text { '- moon' }
          stub(moon).mark { '-' }
          stub(moon).children { moon_kids }
          stub(moon_words).kind { :para }
          stub(moon_words).plain { moon_plain }
          stub(sol).kind { :item }
          stub(sol).line { 4 }
          stub(sol).text { '- sol' }
          stub(sol).mark { '-' }
          stub(sol).children { [sol_words] }
          stub(sol_words).kind { :para }
          stub(sol_words).plain { 'sol' }
        end

        it 'gives headings and items in line order' do
          expect(got).to eq([[1, '# mars'], [3, '- moon'], [4, '- sol']])
        end

        it 'gives the last heading before a row as its owner' do
          expect(rows.to_a.map(&:owner)).to eq([nil, '# mars', '# mars'])
        end

        it 'marks the row of the first text line as top' do
          expect(rows.to_a.first.top).to be(true)
        end

        context 'with a second heading before the last item' do
          let(:nodes) { [heading, moon, heading_two, sol] }
          let(:heading_two) { Object.new }

          before do
            stub(heading_two).kind { :heading }
            stub(heading_two).label { '## sol' }
            stub(heading_two).shown { '## sol' }
            stub(heading_two).line { 2 }
          end

          it 'gives the second heading as owner of the row after it' do
            expect(rows.to_a.map(&:owner)).to eq([nil, '# mars', nil, '## sol'])
          end
        end

        %i[para code quote html].each do |kind|
          context "with a #{kind} node" do
            let(:extra_kind) { kind }

            it 'gives no row for it' do
              expect(got.map(&:first)).to eq([1, 3, 4])
            end

            it 'gives a block row at its line' do
              expect(rows.blocks.map(&:line)).to eq([2])
            end
          end
        end

        it 'gives the heading before a block as its owner' do
          expect(rows.blocks.first.owner).to eq('# mars')
        end

        let(:quoted) { described_class.new("- > note\n").blocks }

        it 'gives a block row for a quote that starts an item' do
          expect(quoted.map(&:line)).to eq([1])
        end

        shared_context 'nested node in an item' do
          let(:moon_kids) { [moon_words, nested] }
          let(:nested) { Object.new }
          let(:nested_kids) { [] }

          before do
            stub(nested).kind { nested_kind }
            stub(nested).line { 2 }
            stub(nested).text { '- nest' }
            stub(nested).mark { '-' }
            stub(nested).children { nested_kids }
          end
        end

        context 'with a nested node in an item' do
          include_context 'nested node in an item'
          let(:nested_kind) { :para }

          it 'gives a block row at the file line of the first nested node' do
            expect(rows.blocks.map(&:line)).to eq([2, 4])
          end

          it 'leaves the nested node out of the size of the item' do
            expect(rows.to_a[1].size).to eq(4)
          end
        end

        context 'with a nested item in an item' do
          include_context 'nested node in an item'
          let(:nested_kind) { :item }

          it 'gives no row of its own for the nested item' do
            expect(got.map(&:first)).to eq([1, 3, 4])
          end
        end

        context 'with two nested items in an item' do
          include_context 'nested node in an item'
          let(:nested_kind) { :item }
          let(:moon_kids) { [moon_words, nested, second] }
          let(:second) { Object.new }

          before { stub(second).kind { :item } }

          it 'gives one block row at the first nested item' do
            expect(rows.blocks.map(&:line)).to eq([2, 4])
          end
        end

        context 'with a nested item and a paragraph after it in an item' do
          include_context 'nested node in an item'
          let(:nested_kind) { :item }
          let(:moon_kids) { [moon_words, nested, after] }
          let(:after) { Object.new }

          before do
            stub(after).kind { :para }
            stub(after).line { 3 }
          end

          it 'gives a block row for the nested item and the paragraph' do
            expect(rows.blocks.map(&:line)).to eq([2, 4, 5])
          end
        end

        context 'with a nested item in a nested item' do
          include_context 'nested node in an item'
          let(:nested_kind) { :item }
          let(:nested_kids) { [nested_words, grand] }
          let(:nested_words) { Object.new }
          let(:grand) { Object.new }
          let(:grand_words) { Object.new }

          before do
            stub(nested_words).kind { :para }
            stub(nested_words).plain { 'moon' }
            stub(grand).kind { :item }
            stub(grand).line { 5 }
            stub(grand).text { '- sol' }
            stub(grand).mark { '-' }
            stub(grand).children { [grand_words] }
            stub(grand_words).kind { :para }
            stub(grand_words).plain { 'sol' }
          end

          it 'gives one block row at the first nested item only' do
            expect(rows.blocks.map(&:line)).to eq([2, 4])
          end
        end

        context 'with text before the first heading' do
          let(:nodes) { [extra, heading, moon, sol] }

          it 'gives no owner to the block before the heading' do
            expect(rows.blocks.map(&:owner)).to eq([nil])
          end
        end

        context 'with text before the first heading after to_a' do
          let(:nodes) { [extra, heading, moon, sol] }

          before { rows.to_a }

          it 'keeps no owner for the block before the heading' do
            expect(rows.blocks.first.owner).to be_nil
          end
        end

        context 'with a rule node' do
          let(:extra_kind) { :rule }

          it 'gives no block for it' do
            expect(rows.blocks).to eq([])
          end
        end

        [
          ['a star call', 'mars(*moon, **sol) now', 22],
          ['a tab', "mars:\tmoon", 10],
          ['a run of tabs', "mars:\t\tmoon", 10],
          ['a line separator', "mars\u2028moon", 9],
          ['a run of line separators', "mars\u2028\u2028moon", 9]
        ].each do |name, plain, size|
          context "with #{name} in the words" do
            let(:moon_plain) { plain }

            it 'counts the squeezed words of the item' do
              expect(rows.to_a[1].size).to eq(size)
            end
          end
        end

        let(:numbers) { rows.both.map { |list| list.map(&:line) } }

        it 'gives the lines of the rows and then the blocks of a text' do
          expect(numbers).to eq([[1, 3, 4], [2]])
        end

        context 'with both lists' do
          subject(:rows) { described_class.new(text) }

          before { mock(blocks_class).new(lines) { blocks }.once }

          it 'parses the lines one time for both lists' do
            rows.both
          end
        end

        def rows_of(source)
          described_class.new(source).to_a.map do |row|
            [row.line, row.text, row.shown, row.top]
          end
        end

        {
          'a heading after empty lines is the top row' => [
            "\n\n# Mars\n## Rules\n",
            [[3, '# Mars', '# Mars', true], [4, '## Rules', '## Rules', false]]
          ],
          'a heading after text is not the top row' => [
            "some text\n# Moon\n",
            [[2, '# Moon', '# Moon', false]]
          ],
          'an empty heading shows its hashes' =>
            ["## \n", [[1, '##', '##', true]]],
          'a heading with markup shows the markup' => [
            "## *Todo*\n", [[1, '##', '## *Todo*', true]]
          ],
          'a heading with a line separator shows a space' => [
            "## To\u2028do\n", [[1, "## To\u2028do", '## To do', true]]
          ],
          'a heading with trailing spaces is trimmed' => [
            "## Rules   \n", [[1, '## Rules', '## Rules', true]]
          ],
          'a heading in a fence is no row' => ["```\n## Lanes\n```\n", []],
          'a dash in a fence is no row' => ["```\n- moon\n```\n", []],
          'a checkbox row is a row' => [
            "- [ ] moon\n", [[1, '- [ ] moon', nil, nil]]
          ],
          'a wrapped row is at its first line' => [
            "- moon: /b.md\n  more\n",
            [[1, '- moon: /b.md', nil, nil]]
          ],
          'a lone dash is a row' => ["-\n", [[1, '-', nil, nil]]],
          'a star row is a dash row' => ["* moon\n", [[1, '- moon', nil, nil]]],
          'a plus row is a dash row' => ["+ moon\n", [[1, '- moon', nil, nil]]],
          'a bare star is a bare dash' => ["*\n", [[1, '-', nil, nil]]],
          'a bare plus is a bare dash' => ["+\n", [[1, '-', nil, nil]]],
          'italic star is no row' => ["*italic*\n", []],
          'bold star is no row' => ["**bold**\n", []],
          'plus one is no row' => ["+1\n", []],
          'an item that starts with a quote is a row' => [
            "- > note\n", [[1, '- > note', nil, nil]]
          ]
        }.each do |title, (source, expected)|
          it "gives the rows of #{title}" do
            expect(rows_of(source)).to eq(expected)
          end
        end

        def owned_rows(source)
          described_class.new(source).to_a.map { |row| [row.owner, row.text] }
        end

        {
          'a locals and a rules section' => [
            "## Locals\n- nova: /a/nova.md\n\n## Rules\n- moon: /b.md\n",
            [
              [nil, '## Locals'], ['## Locals', '- nova: /a/nova.md'],
              [nil, '## Rules'], ['## Rules', '- moon: /b.md']
            ]
          ],
          'a top heading and a rules section' => [
            "# Top\n## Rules\n- moon: /b.md\n",
            [[nil, '# Top'], [nil, '## Rules'], ['## Rules', '- moon: /b.md']]
          ],
          'two rows of one name' => [
            "## Locals\n- nova: /a.md\n- nova: /b.md\n",
            [
              [nil, '## Locals'], ['## Locals', '- nova: /a.md'],
              ['## Locals', '- nova: /b.md']
            ]
          ],
          'an empty text' => ['', []]
        }.each do |title, (source, expected)|
          it "gives the owner and text of the rows of #{title}" do
            expect(owned_rows(source)).to eq(expected)
          end
        end
      end
    end
  end
end
