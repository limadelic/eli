RSpec.describe Eli::Local::Checks::Row::Keyed do
  def hits(text, kind = nil)
    rows, loose = Eli::Local::Rows.new(text).both
    checker = described_class.new(Eli::Local::Rules.new, kind)
    checker.hits([*rows, *loose]).map do |hit|
      [hit.line, hit.id, hit.text]
    end
  end

  it 'leaves a two-word key' do
    expect(hits("## Rules\n- cuke scope: look at venus\n")).to eq([])
  end

  it 'leaves a key with a dash, a dot and a capital' do
    text = "## Rules\n- names-dashes: one\n- ci.watch: one\n- Moon: one\n"

    expect(hits(text)).to eq([])
  end

  it 'leaves a riley quote in riley' do
    expect(hits("## Riley\n- \"Get ready.\"\n")).to eq([])
  end

  it 'reports the riley quote in rules at its line' do
    text = "## Riley\n- \"Get ready.\"\n\n## Rules\n- \"Get ready.\"\n"

    expect(hits(text))
      .to eq([[5, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'leaves a key with a date and a time' do
    expect(hits("## Rules\n- 2025-12-21 10:30: words\n")).to eq([])
  end

  it 'reports a key with a colon and no date at its line' do
    expect(hits("## Rules\n- a:b: words\n"))
      .to eq([[2, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'reports a bare dash and space row' do
    expect(hits("## Rules\n- kld: say it clean\n- \n"))
      .to eq([[3, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'reports a bare dash row' do
    expect(hits("## Rules\n- kld: say it clean\n-\n"))
      .to eq([[3, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'reports a row after a row with a line separator at its line' do
    text = "## Rules\n\n- kld: say\u2028it clean\n- moon main lane\n"

    expect(hits(text))
      .to eq([[4, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'leaves a riley quote with a line separator' do
    expect(hits("## Riley\n- \"say\u2028it clean\"\n")).to eq([])
  end

  it 'leaves a wrapped row with a key and words' do
    text = "## Rules\n- moon: the wind is strong\n  pingas today\n"

    expect(hits(text)).to eq([])
  end

  it 'reports a nested row at its own line' do
    expect(hits("## Rules\n- moon: main lane\n  - mars: nested\n"))
      .to eq([[3, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'reports two nested rows under one row once, at the first' do
    text = "## Rules\n- moon: main lane\n  - mars: one\n  - sol: two\n"

    expect(hits(text))
      .to eq([[3, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'reports a nested row under a nested row once' do
    text = "## Rules\n- moon: main lane\n  - mars: one\n    - sol: two\n"

    expect(hits(text))
      .to eq([[3, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'reports a table of three lines once at its first line' do
    text = "## Rules\n\n| key | words |\n|-----|-------|\n| moon | main |\n"

    expect(hits(text))
      .to eq([[3, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'reports a code block with rows in it once at its first line' do
    text = "## Rules\n\n```\n- moon: in code\n- sol: two\n```\n"

    expect(hits(text))
      .to eq([[3, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'reports each text block after a blank line' do
    text = "## Rules\n\nmain lane\n\nsol here\n"

    expect(hits(text))
      .to eq(
        [
          [3, 'local/keyed', 'must be "- <key>: <words>"'],
          [5, 'local/keyed', 'must be "- <key>: <words>"']
        ]
      )
  end

  it 'reports a text block under todo' do
    expect(hits("## Todo\n\nmain lane here\n"))
      .to eq([[3, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'reports a text block under todo in a fork' do
    expect(hits("## Todo\n\nmain lane here\n", 'fork'))
      .to eq([[3, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'reports a text block under plans in a fork' do
    expect(hits("## Plans\n\nmain lane here\n", 'fork'))
      .to eq([[3, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'leaves a text block under plans in a core' do
    expect(hits("## Plans\n\nmain lane here\n")).to eq([])
  end

  it 'leaves a text block under riley' do
    expect(hits("## Riley\n\nmain lane here\n")).to eq([])
  end

  it 'leaves a text block under a section that is not known' do
    expect(hits("## Mars\n\nmain lane here\n")).to eq([])
  end

  it 'leaves text before the first heading' do
    expect(hits("main lane here\n")).to eq([])
  end

  it 'reports a comment on one line at its line' do
    expect(hits("## Rules\n\n<!-- main lane here -->\n"))
      .to eq([[3, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'reports a comment over three lines once at its first line' do
    text = "## Rules\n\n<!--\nmain lane\nhere\n-->\n"

    expect(hits(text))
      .to eq([[3, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'reports a comment right under a row once, and leaves the row' do
    expect(hits("## Rules\n- moon: main lane\n<!-- sol here -->\n"))
      .to eq([[3, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'leaves a comment under riley' do
    expect(hits("## Riley\n\n<!-- main lane here -->\n")).to eq([])
  end

  it 'leaves a rule' do
    expect(hits("## Rules\n\n---\n")).to eq([])
  end
end
