RSpec.describe Eli::Local::Checks::Cap do
  def hits(text)
    rows = Eli::Local::Rows.new(text).to_a
    described_class.new(Eli::Local::Rules.new).hits(rows).map do |hit|
      [hit.line, hit.id, hit.text]
    end
  end

  def rows(head, count)
    ["#{head}\n", *Array.new(count) { |n| "- mars#{n}: moon\n" }].join
  end

  it 'flags the fifty-first rule' do
    expect(hits(rows('## Rules', 51)))
      .to eq([[52, 'local/cap', 'over 50 rules']])
  end

  it 'leaves fifty rules' do
    expect(hits(rows('## Rules', 50))).to eq([])
  end

  it 'leaves a nested row out of the rules' do
    text = rows('## Rules', 50).sub(
      "- mars49: moon\n", "- mars49: moon\n  - nested: sub row\n"
    )

    expect(hits(text)).to eq([])
  end

  it 'leaves a row in a fence out of the todos' do
    text = "#{rows('## Todo', 10)}\n```\n- mars: moon\n- mars: moon\n```\n"

    expect(hits(text)).to eq([])
  end

  it 'leaves a star row out of the todos' do
    expect(hits("#{rows('## Todo', 10)}* mars: moon\n")).to eq([])
  end

  it 'flags the eleventh keyed todo' do
    expect(hits(rows('## Todo', 11)))
      .to eq([[12, 'local/cap', 'over 10 todos']])
  end

  it 'counts a bare dash row in the todos' do
    expect(hits("#{rows('## Todo', 10)}-\n"))
      .to eq([[12, 'local/cap', 'over 10 todos']])
  end

  it 'leaves ten todos' do
    expect(hits(rows('## Todo', 10))).to eq([])
  end

  it 'leaves eleven rows in riley' do
    expect(hits(rows('## Riley', 11))).to eq([])
  end

  context 'with a section that has no max' do
    let(:rules) { Object.new }
    let(:todos) { Array.new(11) { Object.new } }

    before { stub(rules).bulleted { { '## Todo' => { 'mark' => '-' } } } }

    it 'leaves the todos of it' do
      expect(described_class.new(rules).hits(todos)).to eq([])
    end
  end
end
