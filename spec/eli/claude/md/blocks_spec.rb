module Eli
  module Claude
    module Md
      RSpec.describe Blocks do
        def data(node)
          {
            kind: node.kind, line: node.line, text: node.text,
            depth: node.depth, mark: node.mark,
            children: node.children&.map { |child| data(child) }
          }.compact
        end

        def nodes(text)
          described_class.new(text.split("\n", -1)).nodes
            .map { |node| data(node) }
        end

        cases = {
          'reads a nested item under its parent item' => [
            "- mars\n  - moon\n",
            [
              {
                kind: :item, line: 1, text: '- mars', mark: '-',
                children: [
                  { kind: :para, line: 1, text: 'mars' },
                  {
                    kind: :item, line: 2, text: '- moon', mark: '-',
                    children: [{ kind: :para, line: 1, text: 'moon' }]
                  }
                ]
              }
            ]
          ],
          'reads a fence as one code node' => [
            "```\n- moon\n```\n- sol\n",
            [
              { kind: :code, line: 1, text: '- moon' },
              {
                kind: :item, line: 4, text: '- sol', mark: '-',
                children: [{ kind: :para, line: 1, text: 'sol' }]
              }
            ]
          ],
          'reads indented code as one code node' => [
            "    - moon\n\n- sol\n",
            [
              { kind: :code, line: 1, text: "    - moon\n" },
              {
                kind: :item, line: 3, text: '- sol', mark: '-',
                children: [{ kind: :para, line: 1, text: 'sol' }]
              }
            ]
          ],
          'reads a blockquote as one quote node' => [
            "> - moon\n- sol\n",
            [
              {
                kind: :quote, line: 1,
                children: [
                  {
                    kind: :item, line: 1, text: '- moon', mark: '-',
                    children: [{ kind: :para, line: 1, text: 'moon' }]
                  }
                ]
              },
              {
                kind: :item, line: 2, text: '- sol', mark: '-',
                children: [{ kind: :para, line: 1, text: 'sol' }]
              }
            ]
          ],
          'reads a lazy line after a blockquote into the quote' => [
            "> a\nb\n",
            [
              {
                kind: :quote, line: 1,
                children: [{ kind: :para, line: 1, text: "a\nb" }]
              }
            ]
          ],
          'reads an html comment as one html node' => [
            "<!--\n- moon\n-->\n- sol\n",
            [
              { kind: :html, line: 1, text: "<!--\n- moon\n-->" },
              {
                kind: :item, line: 4, text: '- sol', mark: '-',
                children: [{ kind: :para, line: 1, text: 'sol' }]
              }
            ]
          ],
          'reads html after a paragraph as its own node' => [
            "mars\n<details>\n- moon\n\n- sol\n",
            [
              { kind: :para, line: 1, text: 'mars' },
              { kind: :html, line: 2, text: "<details>\n- moon\n" },
              {
                kind: :item, line: 5, text: '- sol', mark: '-',
                children: [{ kind: :para, line: 1, text: 'sol' }]
              }
            ]
          ],
          'reads html after a list item as its own node' => [
            "## Rules\n- moon: main lane\n<!-- sol here -->\n",
            [
              { kind: :heading, line: 1, text: 'Rules', depth: 2 },
              {
                kind: :item, line: 2, text: '- moon: main lane', mark: '-',
                children: [{ kind: :para, line: 1, text: 'moon: main lane' }]
              },
              { kind: :html, line: 3, text: '<!-- sol here -->' }
            ]
          ],
          'reads a setext heading as one heading node' => [
            "mars\n====\n",
            [{ kind: :heading, line: 1, text: 'mars', depth: 1 }]
          ],
          'reads a star rule' => ["***\n", [{ kind: :rule, line: 1 }]],
          'reads a dash underline as a depth two heading' => [
            "mars\n----\n",
            [{ kind: :heading, line: 1, text: 'mars', depth: 2 }]
          ],
          'joins and trims the lines of a paragraph' => [
            "mars  \n  moon\n",
            [{ kind: :para, line: 1, text: "mars\nmoon" }]
          ],
          'joins and trims the lines of a setext heading' => [
            "mars  \n  moon\n====\n",
            [{ kind: :heading, line: 1, text: "mars\nmoon", depth: 1 }]
          ],
          'reads a closed atx heading without its closing hashes' => [
            "## mars ##\n",
            [{ kind: :heading, line: 1, text: 'mars', depth: 2 }]
          ],
          'reads an ordered item with its mark' => [
            "1) mars\n",
            [
              {
                kind: :item, line: 1, text: '1) mars', mark: '1)',
                children: [{ kind: :para, line: 1, text: 'mars' }]
              }
            ]
          ],
          'reads a tab-indented item as nested under its parent' => [
            "- mars\n\t- moon\n",
            [
              {
                kind: :item, line: 1, text: '- mars', mark: '-',
                children: [
                  { kind: :para, line: 1, text: 'mars' },
                  {
                    kind: :item, line: 2, text: '- moon', mark: '-',
                    children: [{ kind: :para, line: 1, text: 'moon' }]
                  }
                ]
              }
            ]
          ],
          'reads a backtick in a fence info as no fence' => [
            "```a`b\n- moon\n",
            [
              { kind: :para, line: 1, text: '```a`b' },
              {
                kind: :item, line: 2, text: '- moon', mark: '-',
                children: [{ kind: :para, line: 1, text: 'moon' }]
              }
            ]
          ],
          'reads the rows after a fence in a list item' => [
            "## Rules\n- item\n\n  ```\n- one\n  ```\n- five\n",
            [
              { kind: :heading, line: 1, text: 'Rules', depth: 2 },
              {
                kind: :item, line: 2, text: '- item', mark: '-',
                children: [
                  { kind: :para, line: 1, text: 'item' },
                  { kind: :code, line: 3, text: '' }
                ]
              },
              {
                kind: :item, line: 5, text: '- one', mark: '-',
                children: [
                  { kind: :para, line: 1, text: 'one' },
                  { kind: :code, line: 2, text: '' }
                ]
              },
              {
                kind: :item, line: 7, text: '- five', mark: '-',
                children: [{ kind: :para, line: 1, text: 'five' }]
              }
            ]
          ],
          'reads an item indented by one space as a sibling' => [
            "## Rules\n- moon: main lane\n - moon: again\n",
            [
              { kind: :heading, line: 1, text: 'Rules', depth: 2 },
              {
                kind: :item, line: 2, text: '- moon: main lane', mark: '-',
                children: [{ kind: :para, line: 1, text: 'moon: main lane' }]
              },
              {
                kind: :item, line: 3, text: '- moon: again', mark: '-',
                children: [{ kind: :para, line: 1, text: 'moon: again' }]
              }
            ]
          ],
          'reads two ordered items as siblings' => [
            "1. mars\n2. moon\n",
            [
              {
                kind: :item, line: 1, text: '1. mars', mark: '1.',
                children: [{ kind: :para, line: 1, text: 'mars' }]
              },
              {
                kind: :item, line: 2, text: '2. moon', mark: '2.',
                children: [{ kind: :para, line: 1, text: 'moon' }]
              }
            ]
          ],
          'reads a lone dash as an item with no children' => [
            "-\n",
            [{ kind: :item, line: 1, text: '-', mark: '-', children: [] }]
          ],
          'reads a dash with spaces as an item that takes the next line' => [
            "-   \n  moon\n",
            [
              {
                kind: :item, line: 1, text: '-   ', mark: '-',
                children: [{ kind: :para, line: 2, text: 'moon' }]
              }
            ]
          ],
          'reads a one ordered item as interrupting a paragraph' => [
            "mars\n1. moon\n",
            [
              { kind: :para, line: 1, text: 'mars' },
              {
                kind: :item, line: 2, text: '1. moon', mark: '1.',
                children: [{ kind: :para, line: 1, text: 'moon' }]
              }
            ]
          ],
          'reads a two ordered item as a lazy line of a paragraph' => [
            "mars\n2. moon\n",
            [{ kind: :para, line: 1, text: "mars\n2. moon" }]
          ]
        }

        cases.each do |name, (text, expected)|
          it(name) { expect(nodes(text)).to eq(expected) }
        end

        context 'with a setext heading' do
          let(:label) { described_class.new(%w[mars ====]).nodes.first.label }

          it 'labels it with one hash' do
            expect(label).to eq('# mars')
          end
        end

        context 'with a closed atx heading' do
          let(:label) { described_class.new(['## mars ##']).nodes.first.label }

          it 'labels it with its own hashes' do
            expect(label).to eq('## mars')
          end
        end

        context 'with a code node' do
          let(:plain) do
            described_class.new(['```', 'mars', '```']).nodes.first.plain
          end

          it('gives its text') { expect(plain).to eq('mars') }
        end

        context 'with an html node' do
          let(:plain) do
            described_class.new(['<!-- mars -->']).nodes.first.plain
          end

          it('gives its text') { expect(plain).to eq('<!-- mars -->') }
        end

        context 'with an item that has no children' do
          let(:plain) { described_class.new(%w[-]).nodes.first.plain }

          it("gives ''") { expect(plain).to eq('') }
        end
      end
    end
  end
end
