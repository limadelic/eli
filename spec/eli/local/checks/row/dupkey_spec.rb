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

  it 'leaves a repeated dated key' do
    expect(hits("## Rules\n- Dec 21: a\n- Dec 21: b\n")).to eq([])
  end

  it 'leaves a repeated timed key' do
    expect(hits("## Rules\n- 2025-12-21 10:30: a\n- 2025-12-21 10:30: b\n"))
      .to eq([])
  end

  it 'flags a repeated key past a dated row' do
    expect(hits("## Rules\n- moon: a\n- Dec 21: b\n- moon: c\n"))
      .to eq([[4, 'local/dupkey', 'repeats key moon, keep one']])
  end

  it 'flags a repeated key at the first line of a wrapped row' do
    expect(hits("## Rules\n- moon: a\n- moon: b\n  more\n"))
      .to eq([[3, 'local/dupkey', 'repeats key moon, keep one']])
  end

  let(:locals) { "## Locals\n- foo: /moon/foo.md\n- foo: /moon/bar.md\n" }
  let(:repeat) { [[3, 'local/dupkey', 'repeats key foo, keep one']] }

  it 'flags a repeated key under locals' do
    expect(hits(locals)).to eq(repeat)
  end
end
