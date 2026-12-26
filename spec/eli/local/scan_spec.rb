RSpec.describe Eli::Local::Scan do
  def hits(text)
    described_class.new(text).hits.map { |hit| [hit.line, hit.id, hit.text] }
  end

  def todo(count)
    ["## Todo\n", *Array.new(count) { |n| "- mars#{n}: moon\n" }].join
  end

  it 'flags a ruling with no key' do
    expect(hits("## Rules\n- mars moon\n"))
      .to eq([[2, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'gives a text block under rules only the keyed finding' do
    expect(hits("## Rules\n\nshit on 12 dec\n"))
      .to eq([[3, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'gives a nested row no swear, date or length on its parent' do
    long = 'moon ' * 40
    text = "## Rules\n- mars: main lane\n  - sol: shit on 12 dec #{long}\n"

    expect(hits(text))
      .to eq([[3, 'local/keyed', 'must be "- <key>: <words>"']])
  end

  it 'gives a text block under todo in a fork no plan finding' do
    text = "## Riley\n## Todo\n\nship [cut] now\n"
    found = described_class.new(text, file: 'CLAUDE.local.moon.md').hits
    ids = found.map(&:id)

    expect(ids).to include('local/keyed')
    expect(ids).not_to include('local/plans')
  end

  it 'leaves a quoted row in riley' do
    expect(hits("## Riley\n- \"mars moon\"\n")).to eq([])
  end

  it 'runs the normal rules in role mode' do
    text = "# Locals\n\n- main lane here\n"
    found = described_class.new(text, mode: 'role').hits

    expect(found.map { |hit| [hit.line, hit.id] })
      .to eq([[1, 'local/role'], [1, 'local/shape'], [3, 'local/keyed']])
  end

  it 'leaves the rows of locals that are a fork path' do
    expect(hits("## Locals\n- mars: /moon/sol.md\n")).to eq([])
  end

  it 'flags a key of more than 3 words' do
    expect(hits("## Rules\n- mars moon sol moon: x\n"))
      .to eq([[2, 'local/keylen', 'key has more than 3 words, use 3 or less']])
  end

  it 'flags a key that repeats in its section' do
    expect(hits("## Rules\n- mars: a\n- mars: b\n"))
      .to eq([[3, 'local/dupkey', 'repeats key mars, keep one']])
  end

  it 'flags a key that repeats under locals in a fork' do
    text = "## Riley\n- \"Get eli local done.\"\n\n## Locals\n" \
           "- foo: /moon/foo.md\n- foo: /moon/bar.md\n"
    found = described_class.new(text, file: 'CLAUDE.local.mars.md').hits

    expect(found.map { |hit| [hit.line, hit.id] })
      .to include([6, 'local/dupkey'])
  end

  it 'flags a date' do
    expect(hits("## Rules\n- mars: 2026-12-24\n"))
      .to eq([[2, 'local/nodate', 'has a date, cut it']])
  end

  it 'flags a row that names the human' do
    expect(hits("## Rules\n- mars: the human\n"))
      .to eq([[2, 'local/nohuman', 'names the human, cut the name']])
  end

  it 'flags a swear word of the rules' do
    rules = instance_double(Eli::Local::Rules, swears: %w[moon])
    rows = Eli::Local::Rows.new("## Rules\n- mars: moon\n").to_a

    expect(Eli::Local::Checks::Swear.new(rules).hits(rows).map(&:line))
      .to eq([2])
  end

  it 'flags the eleventh todo' do
    expect(hits(todo(11))).to eq([[12, 'local/cap', 'over 10 todos']])
  end

  it 'leaves ten todos' do
    expect(hits(todo(10))).to eq([])
  end

  it 'leaves eleven rows in riley' do
    rows = Array.new(11) { |n| "- \"row #{n}\"\n" }
    expect(hits("## Riley\n#{rows.join}")).to eq([])
  end

  it 'flags a todo row of more than 200 characters' do
    text = "## Todo\n- mars: #{'moon ' * 38}moons\n"

    expect(hits(text))
      .to eq([[2, 'local/linelen', 'over 200 characters, cut 1']])
  end

  it 'leaves a todo row of 200 characters' do
    text = "## Todo\n- mars: #{'moon ' * 38}moon\n"

    expect(hits(text)).to eq([])
  end

  it 'flags a todo row with a mark that is not a dash' do
    expect(hits("## Todo\n* mars: moon\n"))
      .to eq([[2, 'bullet', '* must be -']])
  end

  it 'flags a numbered todo row with its mark' do
    expect(hits("## Todo\n1. mars: moon\n"))
      .to eq([[2, 'bullet', '1. must be -']])
  end

  it 'gives the hits in line order' do
    text = "## Todo\n* mars: moon\n- mars moon\n"

    expect(hits(text).map(&:first)).to eq([2, 3])
  end

  it 'flags nothing when the rules have no swears' do
    rules = Eli::Local::Rules.new
    allow(rules).to receive(:swears).and_return([])

    expect(described_class.new("## Rules\n- mars: moon\n", rules).hits)
      .to eq([])
  end

  it 'flags a swear in capitals in the rules' do
    rules = Eli::Local::Rules.new
    allow(rules).to receive(:swears).and_return(%w[FUCK])

    text = "## Rules\n- mars: fuck\n"
    expect(described_class.new(text, rules).hits.map(&:id))
      .to eq(['local/swear'])
  end

  it 'leaves the todos of a section with no max' do
    rules = Eli::Local::Rules.new
    allow(rules).to receive(:bulleted)
      .and_return('## Todo' => { 'mark' => '-' })

    expect(described_class.new(todo(11), rules).hits).to eq([])
  end

  it 'leaves a todo row of a section with no chars' do
    rules = Eli::Local::Rules.new
    allow(rules).to receive(:bulleted).and_return(
      '## Todo' => { 'mark' => '-', 'max' => 10 }
    )
    text = "## Todo\n- mars: #{'moon ' * 60}moon\n"

    expect(described_class.new(text, rules).hits).to eq([])
  end
end
