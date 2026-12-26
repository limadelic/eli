RSpec.describe Eli::Local::Scan do
  def hits(text, file = 'CLAUDE.local.md', mode: nil)
    described_class.new(text, file:, mode:).hits.map do |hit|
      [hit.line, hit.id, hit.text]
    end
  end

  def fork(text, mode: nil)
    hits(text, 'CLAUDE.local.moon.md', mode:)
  end

  it 'leaves a core in its order' do
    expect(hits("## Locals\n## Riley\n## Todo\n## Rules\n")).to eq([])
  end

  it 'leaves a title, locals, riley and rules in their order' do
    expect(
      hits(
        "# mars\n\n## Locals\n- pluto: /x/pluto.md\n\n## Riley\n" \
        "- \"Get eli local done.\"\n\n## Rules\n- kld: say the result first\n"
      )
    )
      .to eq([])
  end

  it 'flags a section that is out of order' do
    expect(hits("## Todo\n## Riley\n"))
      .to eq(
        [[2, 'local/shape', '"## Riley" must be before "## Todo"']]
      )
  end

  it 'flags locals that is not first' do
    expect(hits("## Riley\n## Locals\n"))
      .to eq(
        [[2, 'local/shape', '"## Locals" must be the first section']]
      )
  end

  it 'flags a section used twice' do
    expect(hits("## Todo\n## Todo\n"))
      .to eq(
        [[2, 'local/shape', '"## Todo" is already at line 1']]
      )
  end

  it 'flags a locals heading used twice' do
    text = "## Locals\n- pluto: /x/pluto.md\n\n## Locals\n- nova: /x/nova.md\n"

    expect(hits(text))
      .to eq(
        [[4, 'local/shape', '"## Locals" is already at line 1']]
      )
  end

  it 'leaves a title and a riley in a fork' do
    expect(fork("# mars\n## Riley\n- \"Get eli local done.\"\n")).to eq([])
  end

  it 'flags a rules heading used twice in a fork' do
    expect(
      fork(
        "## Riley\n- \"Get eli local done.\"\n\n## Rules\n" \
        "- kld: say the result first\n\n## Rules\n- mond: keep it small\n"
      )
    )
      .to eq([[7, 'local/shape', '"## Rules" is already at line 4']])
  end

  it 'flags each locals heading in a fork' do
    expect(
      fork(
        "## Riley\n- \"Get eli local done.\"\n\n## Locals\n" \
        "- pluto: /x/pluto.md\n\n## Locals\n- nova: /x/nova.md\n"
      )
    )
      .to eq(
        [
          [
            4, 'local/shape', '"## Locals" is not for a fork, use ' \
                              '"## Riley", "## Todo", "## Plans", ' \
                              '"## Cards" or "## Rules"'
          ],
          [
            7, 'local/shape', '"## Locals" is not for a fork, use ' \
                              '"## Riley", "## Todo", "## Plans", ' \
                              '"## Cards" or "## Rules"'
          ]
        ]
      )
  end

  it 'flags a heading that is not a section' do
    expect(hits("## Zebra\n"))
      .to eq(
        [
          [
            1, 'local/shape', '"## Zebra" is not a section, use ' \
                 '"## Locals", "## Riley", "## Todo", "## Plans", ' \
                 '"## Cards" or "## Rules"'
          ]
        ]
      )
  end

  it 'flags a single hash locals heading' do
    expect(hits("# Locals\n"))
      .to eq(
        [[1, 'local/shape', '"# Locals" is not a section, use "## Locals"']]
      )
  end

  it 'leaves a title above the sections' do
    expect(hits("# Mars\n## Rules\n")).to eq([])
  end

  it 'leaves a title after blank lines' do
    expect(hits("\n\n# Mars\n## Rules\n- kld: say it\n")).to eq([])
  end

  it 'flags a title after a line of text' do
    expect(hits("some text\n# Moon\n## Rules\n- kld: say it\n"))
      .to eq(
        [
          [
            2, 'local/shape', '"# Moon" is not a section, use ' \
                 '"## Locals", "## Riley", "## Todo", "## Plans", ' \
                 '"## Cards" or "## Rules"'
          ]
        ]
      )
  end

  it 'flags locals after a title that is not first' do
    expect(hits("# mars\n## Riley\n## Locals\n"))
      .to eq(
        [[3, 'local/shape', '"## Locals" must be the first section']]
      )
  end

  it 'flags a row under a title before any section' do
    expect(hits("# mars\n- sol: moon\n"))
      .to eq(
        [
          [
            2, 'local/shape', 'row is under no section, use ' \
                 '"## Locals", "## Riley", "## Todo", "## Plans", ' \
                 '"## Cards" or "## Rules"'
          ]
        ]
      )
  end

  it 'flags a second title after the first' do
    expect(hits("# mars\n# sol\n## Rules\n- kld: say it\n"))
      .to eq(
        [
          [
            2, 'local/shape', '"# sol" is not a section, use ' \
                 '"## Locals", "## Riley", "## Todo", "## Plans", ' \
                 '"## Cards" or "## Rules"'
          ]
        ]
      )
  end

  it 'flags a single hash heading lower down' do
    expect(hits("## Rules\n- kld: say it\n\n# sol\n"))
      .to eq(
        [
          [
            4, 'local/shape', '"# sol" is not a section, use ' \
                 '"## Locals", "## Riley", "## Todo", "## Plans", ' \
                 '"## Cards" or "## Rules"'
          ]
        ]
      )
  end

  it 'flags a row under no section once' do
    expect(hits("- mars: moon\n- sol: moon\n"))
      .to eq(
        [
          [
            1, 'local/shape', 'row is under no section, use ' \
                 '"## Locals", "## Riley", "## Todo", "## Plans", ' \
                 '"## Cards" or "## Rules"'
          ]
        ]
      )
  end

  it 'flags an h1 locals heading next to a h2 locals section' do
    text = "# Locals\n- pluto: /x/pluto.md\n\n## Locals\n- nova: /x/nova.md\n"

    expect(hits(text))
      .to eq(
        [[1, 'local/shape', '"# Locals" is not a section, use "## Locals"']]
      )
  end

  it 'flags a locals heading in a fork' do
    expect(fork("## Locals\n"))
      .to eq(
        [
          [
            1, 'local/shape', '"## Locals" is not for a fork, use ' \
                 '"## Riley", "## Todo", "## Plans", ' \
                              '"## Cards" or "## Rules"'
          ],
          [1, 'local/shape', 'a fork has no "## Riley"']
        ]
      )
  end

  it 'flags a fork heading that is not a section' do
    expect(fork("## Riley\n- moon: /x/mars.md\n## Mars\n"))
      .to eq(
        [
          [
            3, 'local/shape', '"## Mars" is not a section, use ' \
                 '"## Riley", "## Todo", "## Plans", ' \
                              '"## Cards" or "## Rules"'
          ]
        ]
      )
  end

  it 'flags riley that is not the first section of a fork' do
    expect(fork("## Todo\n## Riley\n"))
      .to eq(
        [[2, 'local/shape', '"## Riley" must be the first section of a fork']]
      )
  end

  it 'flags a fork with no riley' do
    expect(fork("## Todo\n"))
      .to eq(
        [[1, 'local/shape', 'a fork has no "## Riley"']]
      )
  end

  it 'flags plans that does not follow riley in a fork' do
    expect(fork("## Riley\n## Todo\n## Plans\n"))
      .to eq(
        [[3, 'local/shape', '"## Plans" must come right after "## Riley"']]
      )
  end

  it 'leaves plans that follows riley in a fork' do
    expect(fork("## Riley\n## Plans\n")).to eq([])
  end

  it 'leaves riley, plans, todo and rules in a fork' do
    expect(fork("## Riley\n## Plans\n## Todo\n## Rules\n")).to eq([])
  end

  it 'leaves riley, plans, cards, todo and rules in a fork' do
    expect(fork("## Riley\n## Plans\n## Cards\n## Todo\n## Rules\n"))
      .to eq([])
  end

  it 'leaves riley, cards, todo and rules in a fork' do
    expect(fork("## Riley\n## Cards\n## Todo\n## Rules\n")).to eq([])
  end

  it 'leaves riley, todo, plans, cards and rules in a core' do
    expect(hits("## Locals\n## Riley\n## Todo\n## Plans\n## Cards\n## Rules\n"))
      .to eq([])
  end

  it 'flags a single hash locals heading in a fork' do
    expect(fork("## Riley\n- \"Get eli local done.\"\n\n# Locals\n"))
      .to eq(
        [
          [
            4, 'local/shape', '"# Locals" is not for a fork, use ' \
                              '"## Riley", "## Todo", "## Plans", ' \
                              '"## Cards" or "## Rules"'
          ]
        ]
      )
  end

  it 'flags a locals heading before riley as the only hit' do
    expect(
      fork(
        "## Locals\n- pluto: /x/pluto.md\n\n## Riley\n" \
        "- \"Get eli local done.\"\n"
      )
    )
      .to eq(
        [
          [
            1, 'local/shape', '"## Locals" is not for a fork, use ' \
                              '"## Riley", "## Todo", "## Plans", ' \
                              '"## Cards" or "## Rules"'
          ]
        ]
      )
  end

  it 'leaves riley, todo and rules in a fork' do
    expect(
      fork(
        "## Riley\n- \"Get eli local done.\"\n\n## Todo\n" \
        "- cukes: write the fork shape\n\n## Rules\n- kld: say it\n"
      )
    )
      .to eq([])
  end

  it 'leaves a core with no riley' do
    expect(hits("## Rules\n- kld: say the result first\n")).to eq([])
  end

  it 'flags an empty heading' do
    expect(hits("## \n"))
      .to eq(
        [
          [
            1, 'local/shape', '"##" is not a section, use ' \
                 '"## Locals", "## Riley", "## Todo", "## Plans", ' \
                 '"## Cards" or "## Rules"'
          ]
        ]
      )
  end

  it 'flags a heading with markup as written' do
    expect(hits("## *Todo*\n"))
      .to eq(
        [
          [
            1, 'local/shape', '"## *Todo*" is not a section, use ' \
                 '"## Locals", "## Riley", "## Todo", "## Plans", ' \
                 '"## Cards" or "## Rules"'
          ]
        ]
      )
  end

  it 'flags a heading with a line separator as a space' do
    expect(hits("## To\u2028do\n"))
      .to eq(
        [
          [
            1, 'local/shape', '"## To do" is not a section, use ' \
                 '"## Locals", "## Riley", "## Todo", "## Plans", ' \
                 '"## Cards" or "## Rules"'
          ]
        ]
      )
  end

  it 'leaves a heading with spaces after it' do
    expect(hits("## Rules   \n- kld: say it clean\n")).to eq([])
  end

  it 'leaves plans and cards in their order' do
    expect(hits("## Locals\n## Riley\n## Todo\n## Plans\n## Cards\n## Rules\n"))
      .to eq([])
  end

  it 'leaves plans and cards that are missing or empty' do
    expect(hits("## Riley\n## Plans\n## Cards\n## Rules\n")).to eq([])
  end

  it 'flags cards that is after rules' do
    expect(hits("## Rules\n## Cards\n"))
      .to eq([[2, 'local/shape', '"## Cards" must be before "## Rules"']])
  end

  it 'flags a card line of 201 characters' do
    expect(hits("## Cards\n- 7: #{'x' * 198}\n"))
      .to eq([[2, 'local/linelen', 'over 200 characters, cut 1']])
  end

  it 'leaves a heading in a fence' do
    expect(hits("```\n## Lanes\n```\n")).to eq([])
  end
end
