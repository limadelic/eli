RSpec.describe Eli::Local::Checks::Row::Keyed do
  def hits(text)
    rows = Eli::Local::Rows.new(text).to_a
    described_class.new(Eli::Local::Rules.new).hits(rows).map do |hit|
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
end
