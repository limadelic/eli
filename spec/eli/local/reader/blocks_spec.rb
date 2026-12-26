RSpec.describe Eli::Local::Reader::Blocks do
  def data(node)
    {
      kind: node.kind, line: node.line, text: node.text,
      depth: node.depth, mark: node.mark,
      children: node.children&.map { |child| data(child) }
    }.compact
  end

  def nodes(text)
    described_class.new(text.split("\n", -1)).nodes.map { |node| data(node) }
  end

  cases = {
    'nested item' => [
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
    'fence' => [
      "```\n- moon\n```\n- sol\n",
      [
        { kind: :code, line: 1, text: '- moon' },
        {
          kind: :item, line: 4, text: '- sol', mark: '-',
          children: [{ kind: :para, line: 1, text: 'sol' }]
        }
      ]
    ],
    'indented code' => [
      "    - moon\n\n- sol\n",
      [
        { kind: :code, line: 1, text: "    - moon\n" },
        {
          kind: :item, line: 3, text: '- sol', mark: '-',
          children: [{ kind: :para, line: 1, text: 'sol' }]
        }
      ]
    ],
    'blockquote' => [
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
    'html comment' => [
      "<!--\n- moon\n-->\n- sol\n",
      [
        { kind: :html, line: 1, text: "<!--\n- moon\n-->" },
        {
          kind: :item, line: 4, text: '- sol', mark: '-',
          children: [{ kind: :para, line: 1, text: 'sol' }]
        }
      ]
    ],
    'details after paragraph' => [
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
    'setext heading' => [
      "mars\n====\n",
      [{ kind: :heading, line: 1, text: 'mars', depth: 1 }]
    ],
    'closed atx heading' => [
      "## mars ##\n",
      [{ kind: :heading, line: 1, text: 'mars', depth: 2 }]
    ],
    'ordered mark' => [
      "1) mars\n",
      [
        {
          kind: :item, line: 1, text: '1) mars', mark: '1)',
          children: [{ kind: :para, line: 1, text: 'mars' }]
        }
      ]
    ],
    'tab nested item' => [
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
    'backtick fence info' => [
      "```a`b\n- moon\n",
      [
        { kind: :para, line: 1, text: '```a`b' },
        {
          kind: :item, line: 2, text: '- moon', mark: '-',
          children: [{ kind: :para, line: 1, text: 'moon' }]
        }
      ]
    ],
    'rows after fence in item' => [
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
    'one space indent' => [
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
    'sibling ordered item' => [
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
    ]
  }

  cases.each do |name, (text, expected)|
    it(name) { expect(nodes(text)).to eq(expected) }
  end
end
