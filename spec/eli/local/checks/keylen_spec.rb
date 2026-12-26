RSpec.describe Eli::Local::Checks::Row::Keylen do
  def hits(text)
    rows = Eli::Local::Rows.new(text).to_a
    described_class.new(Eli::Local::Rules.new).hits(rows).map do |hit|
      [hit.line, hit.id, hit.text]
    end
  end

  it 'leaves a key of three words' do
    expect(hits("## Rules\n- error exit code: no exit-code steps\n")).to eq([])
  end

  it 'flags a key of four words at its line' do
    expect(hits("## Rules\n\n- error exit code now: a\n"))
      .to eq([[3, 'local/keylen', 'key has more than 3 words, use 3 or less']])
  end

  it 'leaves a long key that has a date' do
    expect(hits("## Rules\n\n- dec 21 2025 kld now x: keep it\n")).to eq([])
  end

  it 'flags a long key with no date at its line' do
    expect(hits("## Rules\n\n- error exit code now and then: a\n"))
      .to eq([[3, 'local/keylen', 'key has more than 3 words, use 3 or less']])
  end

  it 'leaves a key split over the line end' do
    expect(hits("## Rules\n- error exit\n  code now: a\n")).to eq([])
  end
end
