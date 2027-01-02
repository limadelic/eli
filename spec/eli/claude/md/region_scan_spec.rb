module Eli
  module Claude
    module Md
      RSpec.describe RegionScan do
        def regions(input = text)
          described_class.new(input.lines).regions
        end

        def texts(input = text)
          regions(input).map { |region| region.bullets.map(&:text) }
        end

        def names
          regions.map(&:name)
        end

        def rule_texts(rule)
          texts("# Mars\n- a\n#{rule}\nb\n")
        end

        def item_texts(item)
          texts("# Sol\n- a\n#{item}\n- b\n")
        end

        context 'with a heading of each level' do
          let(:text) { "# Mars\n- a\n## Moon\n- b\n" }
          let(:answer) { %w[Mars Moon] }

          it 'starts a region at each heading of any level' do
            expect(names).to eq(answer)
          end
        end

        context 'with a bullet under each of two headings' do
          let(:text) { "# Mars\n- a\n# Moon\n- b\n" }
          let(:answer) { [['a'], ['b']] }

          it 'gives each region its own bullets' do
            expect(texts).to eq(answer)
          end
        end

        context 'with headings on lines 2 and 4' do
          let(:text) { "x\n# Mars\n- a\n## Moon\n" }
          let(:answer) { [2, 4] }

          it 'keeps the line of each heading' do
            expect(regions.map(&:line)).to eq(answer)
          end
        end

        context 'with a bullet before a heading' do
          let(:text) { "- a\n# Mars\n" }
          let(:answer) { [nil, 'Mars'] }

          it 'gives the bullets before the first heading no name' do
            expect(names).to eq(answer)
          end
        end

        context 'with continuation lines' do
          let(:text) { "# Mars\n- a\n  b\n  c\n" }
          let(:answer) { [['a b c']] }

          it 'joins the continuation lines of a bullet with one space' do
            expect(texts).to eq(answer)
          end
        end

        context 'with a blank line after a bullet' do
          let(:text) { "# Mars\n- a\n\nb\n" }
          let(:answer) { [['a']] }

          it 'ends a bullet at a blank line' do
            expect(texts).to eq(answer)
          end
        end

        context 'with bullets of three marks' do
          let(:text) { "# Mars\n- a\n* b\n+ c\n" }
          let(:answer) { %w[- * +] }

          it 'keeps the mark of each bullet' do
            expect(regions.first.bullets.map(&:mark)).to eq(answer)
          end
        end

        context 'with a bullet on line 3' do
          let(:text) { "# Mars\n\n- a\n" }
          let(:answer) { [3] }

          it 'keeps the line of each bullet' do
            expect(regions.first.bullets.map(&:line)).to eq(answer)
          end
        end

        context 'with an indented bullet' do
          let(:text) { "# Mars\n- a\n  - b\n" }
          let(:answer) { [0, 2] }

          it 'keeps the depth of an indented bullet' do
            expect(regions.first.bullets.map(&:depth)).to eq(answer)
          end
        end

        context 'with a horizontal rule after a bullet' do
          let(:rules) { ['* * *', '- - -', '---', '***', '___'] }
          let(:answer) { [[['a']]] * rules.size }

          it 'ends a bullet at a horizontal rule and is no bullet' do
            expect(rules.map { |rule| rule_texts(rule) }).to eq(answer)
          end
        end

        context 'with a table row after a bullet' do
          let(:text) { "# Sol\n- a\n| x | y |\n- b\n" }
          let(:answer) { [%w[a b]] }

          it 'ends a bullet at a table row' do
            expect(texts).to eq(answer)
          end
        end

        context 'with a numbered item 1' do
          let(:items) { ['1. x', '1) y'] }
          let(:answer) { [[%w[a b]]] * items.size }

          it 'ends a bullet at item 1' do
            expect(items.map { |item| item_texts(item) }).to eq(answer)
          end
        end

        context 'with a numbered item after 1' do
          let(:text) { "# Sol\n- a\n2026. text\n" }
          let(:answer) { [['a 2026. text']] }

          it 'keeps a numbered item after 1 as text of the bullet' do
            expect(texts).to eq(answer)
          end
        end

        context 'with closing hashes on a heading' do
          let(:text) { "# Mars #\n" }
          let(:answer) { %w[Mars] }

          it 'drops the closing hashes of a heading' do
            expect(names).to eq(answer)
          end
        end

        context 'with a hash that touches the heading name' do
          let(:text) { "# C#\n" }
          let(:answer) { %w[C#] }

          it 'keeps a hash that touches the heading name' do
            expect(names).to eq(answer)
          end
        end

        context 'with a code span in a bullet' do
          let(:text) { "# Mars\n- `[a](b.md)` c\n" }
          let(:answer) { [['`[a](b.md)` c']] }

          it 'keeps the code spans of a bullet as its text' do
            expect(texts).to eq(answer)
          end
        end
      end
    end
  end
end
