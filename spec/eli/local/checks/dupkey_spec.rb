RSpec.describe Eli::Local::Checks::Row::Dupkey do
  def hits(text)
    rows = Eli::Local::Rows.new(text).to_a
    described_class.new(nil).hits(rows).map do |hit|
      [hit.line, hit.id, hit.text]
    end
  end

  it 'leaves distinct two-word keys' do
    expect(hits("## Rules\n- error exit: a\n- error code: b\n")).to eq([])
  end

  it 'leaves the same key in todo and in rules' do
    expect(hits("## Todo\n- cukes: a\n## Rules\n- cukes: b\n")).to eq([])
  end

  it 'flags a repeated two-word key at its second line' do
    expect(hits("## Rules\n\n- error exit: a\n- error exit: b\n"))
      .to eq([[4, 'local/dupkey', 'repeats key error exit, keep one']])
  end
end
