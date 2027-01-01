module Eli
  module Claude
    module Md
      RSpec.describe Document do
        describe '#size' do
          def size
            described_class.new(text).size
          end

          context 'with 201 rows' do
            let(:text) { "x\n" * 201 }
            let(:answer) { 201 }

            it 'counts the rows of a file' do
              expect(size).to eq(answer)
            end
          end

          context 'with 200 rows and a last row without a newline' do
            let(:text) { "x\n" * 200 + 'y' }
            let(:answer) { 201 }

            it 'counts a last row without a newline' do
              expect(size).to eq(answer)
            end
          end

          context 'with 201 rows ending in bare cr' do
            let(:text) { "x\r" * 201 }
            let(:answer) { 201 }

            it 'counts a bare cr as a line end' do
              expect(size).to eq(answer)
            end
          end

          context 'with 200 crlf line ends' do
            let(:text) { "x\r\n" * 200 }
            let(:answer) { 200 }

            it 'counts a crlf as one line end' do
              expect(size).to eq(answer)
            end
          end

          context 'with an empty file' do
            let(:text) { '' }
            let(:answer) { 0 }

            it 'counts no rows in an empty file' do
              expect(size).to eq(answer)
            end
          end
        end

        describe '#lines' do
          it 'gives the rows without line ends' do
            expect(described_class.new("a\r\nb\n").lines).to eq(%w[a b])
          end
        end

        describe '#links' do
          def links
            described_class.new(text, '.').links.map do |link|
              [link.line, link.region, link.target]
            end
          end

          context 'with an empty file' do
            let(:text) { '' }
            let(:answer) { [] }

            it 'gives no links in an empty file' do
              expect(links).to eq(answer)
            end
          end

          context 'with a heading and a bullet' do
            let(:text) { "x\n# Mars\n- [a](b.md)\n" }
            let(:answer) { [[3, 'Mars', 'b.md']] }

            it 'keeps the line, region and target of each link' do
              expect(links).to eq(answer)
            end
          end

          context 'with front matter' do
            let(:text) { "---\nname: x\ndescription: y\n---\n[a](pluto.md)\n" }
            let(:answer) { [[5, nil, 'pluto.md']] }

            it 'counts the front matter rows in the line' do
              expect(links).to eq(answer)
            end
          end

          context 'with a link before any heading' do
            let(:text) { "[a](b.md)\n" }
            let(:answer) { [[1, nil, 'b.md']] }

            it 'gives the links before the first heading no region' do
              expect(links).to eq(answer)
            end
          end

          context 'with two links on a line' do
            let(:text) { "[a](b.md) [c](d.md)\n" }
            let(:answer) { [1, 1] }

            it 'gives each link of a line' do
              expect(links.map(&:first)).to eq(answer)
            end
          end

          context 'with links in front matter and fenced code' do
            let(:text) do
              "---\n[a](x.md)\n---\n```\n[b](y.md)\n```\n[c](z.md)\n"
            end
            let(:answer) { [[7, nil, 'z.md']] }

            it 'skips the links in fenced code and front matter' do
              expect(links).to eq(answer)
            end
          end

          context 'with a reference definition' do
            let(:text) { "[x]: b.md\n" }
            let(:answer) { [[1, nil, 'b.md']] }

            it 'keeps the target of a reference definition' do
              expect(links).to eq(answer)
            end
          end

          context 'with a link in a code span' do
            let(:text) { "`[a](b.md)` [c](d.md)\n" }
            let(:answer) { [[1, nil, 'd.md']] }

            it 'skips a link inside a code span' do
              expect(links).to eq(answer)
            end
          end

          context 'with a link in a code span of two backticks' do
            let(:text) { "``[a](b.md)`` [c](d.md)\n" }
            let(:answer) { [[1, nil, 'd.md']] }

            it 'skips a link inside a code span of two backticks' do
              expect(links).to eq(answer)
            end
          end

          context 'with a backtick and no closing one' do
            let(:text) { "` [a](b.md)\n" }
            let(:answer) { [[1, nil, 'b.md']] }

            it 'keeps a link after a backtick with no closing one' do
              expect(links).to eq(answer)
            end
          end

          context 'with a target in angle brackets' do
            let(:text) { "[a](<my file.md>)\n" }
            let(:answer) { [[1, nil, 'my file.md']] }

            it 'keeps a target in angle brackets with a space' do
              expect(links).to eq(answer)
            end
          end

          context 'with a reference target in angle brackets' do
            let(:text) { "[ref]: <my file.md>\n" }
            let(:answer) { [[1, nil, 'my file.md']] }

            it 'keeps a reference target in angle brackets with a space' do
              expect(links).to eq(answer)
            end
          end

          context 'with a target that has balanced parentheses' do
            let(:text) { "[a](paren(1).md)\n" }
            let(:answer) { [[1, nil, 'paren(1).md']] }

            it 'keeps a target with balanced parentheses' do
              expect(links).to eq(answer)
            end
          end

          context 'with an image inside a link' do
            let(:text) { "[![alt](badge.png)](moon.md)\n" }
            let(:answer) { [[1, nil, 'moon.md']] }

            it 'skips an image inside a link and keeps the link' do
              expect(links).to eq(answer)
            end
          end

          context 'with a target that has a space and no brackets' do
            let(:text) { "[a](my file.md)\n" }
            let(:answer) { [] }

            it 'gives no link to a target with a space and no angle brackets' do
              expect(links).to eq(answer)
            end
          end

          context 'with a title in double quotes' do
            let(:text) { "[a](moon.md \"Title\")\n" }
            let(:answer) { [[1, nil, 'moon.md']] }

            it 'keeps the target before a title in double quotes' do
              expect(links).to eq(answer)
            end
          end

          context 'with a title in single quotes' do
            let(:text) { "[a](moon.md 'Title')\n" }
            let(:answer) { [[1, nil, 'moon.md']] }

            it 'keeps the target before a title in single quotes' do
              expect(links).to eq(answer)
            end
          end

          context 'with brackets in the link text' do
            let(:text) { "[a [b] c](moon.md)\n" }
            let(:answer) { [[1, nil, 'moon.md']] }

            it 'keeps a link whose text has brackets' do
              expect(links).to eq(answer)
            end
          end

          context 'with an image alone' do
            let(:text) { "![a](moon.md)\n" }
            let(:answer) { [] }

            it 'gives no link for an image' do
              expect(links).to eq(answer)
            end
          end

          context 'with a link in a footnote' do
            let(:text) { "Note[^1].\n\n[^1]: [b](moon.md)\n" }
            let(:answer) { [[3, nil, 'moon.md']] }

            it 'keeps a link in a footnote on its line' do
              expect(links).to eq(answer)
            end
          end
        end

        describe '#regions' do
          def regions(input = text)
            described_class.new(input).regions
          end

          def texts(input = text)
            described_class.new(input).regions.map do |region|
              region.bullets.map(&:text)
            end
          end

          def names
            regions.map(&:name)
          end

          def pairs
            bullets = regions.first.bullets
            [bullets.map(&:text), bullets.map(&:line)]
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

          context 'with front matter that has a heading' do
            let(:text) { "---\n# Hidden\n- x\n---\n# Mars\n- a\n" }
            let(:answer) { %w[Mars] }

            it 'skips the front matter' do
              expect(names).to eq(answer)
            end
          end

          context 'with fenced code of ``` and ~~~' do
            let(:text) { "# Mars\n```\n# x\n- a\n```\n~~~\n* b\n~~~\n- c\n" }
            let(:answer) { [['c']] }

            it 'skips fenced code with ``` and ~~~' do
              expect(texts).to eq(answer)
            end
          end

          context 'with a longer fence and a shorter one inside' do
            let(:text) { "# Sol\n````\n```\n- a\n```\n````\n- b\n" }
            let(:answer) { [['b'], [7]] }

            it 'closes a fence only with the same mark, at least as long' do
              expect(pairs).to eq(answer)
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

          context 'with a line of only hashes' do
            let(:text) { "#\n- a\n" }
            let(:answer) { [nil] }

            it 'gives no region to a line of only hashes' do
              expect(names).to eq(answer)
            end
          end

          context 'with a line of hashes and spaces' do
            let(:text) { "# Mars\n##  \n- a\n" }
            let(:answer) { %w[Mars] }

            it 'gives no region to a line of hashes and spaces' do
              expect(names).to eq(answer)
            end
          end

          context 'with a line of only hashes after a bullet' do
            let(:text) { "# Mars\n- a\n##\n  b\n" }
            let(:answer) { [['a']] }

            it 'ends a bullet at a line of only hashes' do
              expect(texts).to eq(answer)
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
end
