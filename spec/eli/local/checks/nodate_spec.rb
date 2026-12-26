RSpec.describe Eli::Local::Checks::Nodate do
  def hits(text)
    rows = Eli::Local::Rows.new(text).to_a
    described_class.new(Eli::Local::Rules.new).hits(rows).map do |hit|
      [hit.line, hit.id, hit.text]
    end
  end

  it 'leaves decide later and march on' do
    text = "## Rules\n- moon: decide later\n- saturn: march on\n"
    expect(hits(text)).to eq([])
  end

  it 'flags a date after a Unicode line separator at its line, id and text' do
    expect(hits("## Rules\n\n- kld: say\u2028it on 12 dec\n"))
      .to eq([[3, 'local/nodate', 'has a date, cut it']])
  end

  it 'flags a date in code, a link label and bold at the row line' do
    text = "## Rules\n- moon: `on 12 dec`\n- sol: [on 12 dec](x)\n" \
           "- mars: **on 12 dec**\n"
    expect(hits(text).map(&:first)).to eq([2, 3, 4])
  end

  it 'flags a date split over the line end at the row line' do
    expect(hits("## Rules\n- moon: shipped Dec\n  21\n"))
      .to eq([[2, 'local/nodate', 'has a date, cut it']])
  end

  it 'flags a key with a date split over the line end, key form once' do
    expect(hits("## Rules\n- Dec\n  21: keep it\n"))
      .to eq([[2, 'local/nodate', 'key has a date, use "- <key>: <words>"']])
  end

  it 'flags a key with a date once, use the key form' do
    expect(hits("## Rules\n\n- Dec 21 2025: keep it\n"))
      .to eq([[3, 'local/nodate', 'key has a date, use "- <key>: <words>"']])
  end

  it 'flags a date in the key and the name, once for the key' do
    expect(hits("## Rules\n\n- Dec 21 2025, the human: keep it\n"))
      .to eq([[3, 'local/nodate', 'key has a date, use "- <key>: <words>"']])
  end

  it 'flags a key with a date and a time once, use the key form' do
    expect(hits("## Rules\n\n- 2025-12-21 10:30: words\n"))
      .to eq([[3, 'local/nodate', 'key has a date, use "- <key>: <words>"']])
  end

  it 'flags a time in the key and a date in the words, one line each' do
    expect(hits("## Rules\n\n- 2025-12-21 10:30: cut it on 12 dec\n"))
      .to eq(
        [
          [3, 'local/nodate', 'key has a date, use "- <key>: <words>"'],
          [3, 'local/nodate', 'has a date, cut it']
        ]
      )
  end

  it 'flags a date in the key and a date in the words, one line each' do
    expect(hits("## Rules\n\n- Dec 21 2025: cut it on 12 dec\n"))
      .to eq(
        [
          [3, 'local/nodate', 'key has a date, use "- <key>: <words>"'],
          [3, 'local/nodate', 'has a date, cut it']
        ]
      )
  end

  it 'flags a date in the key and the name in the words, key line only' do
    expect(hits("## Rules\n\n- Dec 21 2025: the human said keep\n"))
      .to eq([[3, 'local/nodate', 'key has a date, use "- <key>: <words>"']])
  end

  let(:iso) { "## Rules\n- mars: 2026-12-24\n" }

  it 'flags an iso date in the words at its line' do
    expect(hits(iso)).to eq([[2, 'local/nodate', 'has a date, cut it']])
  end

  it 'leaves a nested row out of the rules' do
    expect(hits("## Rules\n- mars: main lane\n  - sol: on 12 dec\n")).to eq([])
  end
end
