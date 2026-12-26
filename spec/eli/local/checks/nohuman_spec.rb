RSpec.describe Eli::Local::Checks::Nohuman do
  def hits(text)
    rows = Eli::Local::Rows.new(text).to_a
    described_class.new(Eli::Local::Rules.new).hits(rows).map do |hit|
      [hit.line, hit.id, hit.text]
    end
  end

  it 'leaves the humane way and humans first' do
    text = "## Rules\n- moon: the humane way\n- saturn: humans first\n"
    expect(hits(text)).to eq([])
  end

  it 'flags the human in capitals at its line, id and text' do
    expect(hits("## Rules\n\n- moon: The Human asked\n"))
      .to eq([[3, 'local/nohuman', 'names the human, cut the name']])
  end

  it 'flags the human in lowercase at its line, id and text' do
    expect(hits("## Rules\n- mars: the human\n"))
      .to eq([[2, 'local/nohuman', 'names the human, cut the name']])
  end

  it 'leaves the name in the key of a ruling with a date in its key' do
    expect(hits("## Rules\n\n- Dec 21 2025, the human: keep it\n")).to eq([])
  end

  it 'flags the name in the words of a ruling with a date in its key' do
    expect(hits("## Rules\n\n- Dec 21 2025: the human said keep\n"))
      .to eq([[3, 'local/nohuman', 'names the human, cut the name']])
  end

  it 'flags the name in the words of a ruling with a time in its key' do
    expect(hits("## Rules\n\n- 2025-12-21 10:30: the human said keep\n"))
      .to eq([[3, 'local/nohuman', 'names the human, cut the name']])
  end

  it 'flags the name in a key with no date at its line' do
    expect(hits("## Rules\n\n- the human now: keep it\n"))
      .to eq([[3, 'local/nohuman', 'names the human, cut the name']])
  end

  it 'flags the name in code, a link label and bold at the row line' do
    text = "## Rules\n- moon: `the human`\n- sol: [the human](x)\n" \
           "- mars: **the human**\n"
    expect(hits(text).map(&:first)).to eq([2, 3, 4])
  end

  it 'flags the name on a wrapped second line at the row line' do
    expect(hits("## Rules\n- moon: the wind is strong\n  the human\n"))
      .to eq([[2, 'local/nohuman', 'names the human, cut the name']])
  end
end
