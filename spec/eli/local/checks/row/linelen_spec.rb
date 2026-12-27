RSpec.describe Eli::Local::Checks::Row::Linelen do
  def hits(text)
    rows = Eli::Local::Rows.new(text).to_a
    described_class.new(Eli::Local::Rules.new).hits(rows).map do |hit|
      [hit.line, hit.id, hit.text]
    end
  end

  it 'leaves a row of 200 characters' do
    expect(hits("## Rules\n- kld: #{'x' * 195}\n")).to eq([])
  end

  it 'flags a row of 201 characters at its line' do
    expect(hits("## Rules\n\n- kld: #{'x' * 196}\n"))
      .to eq(
        [[3, 'local/linelen', 'over 200 characters, cut 1']]
      )
  end

  it 'flags a todo row of 201 characters at its line' do
    expect(hits("## Todo\n- mars: #{'moon ' * 38}moons\n"))
      .to eq([[2, 'local/linelen', 'over 200 characters, cut 1']])
  end

  it 'leaves a todo row of 200 characters' do
    expect(hits("## Todo\n- mars: #{'moon ' * 38}moon\n")).to eq([])
  end

  it 'leaves a long riley line' do
    expect(hits("## Riley\n- \"#{'x' * 300}\"\n")).to eq([])
  end

  it 'counts a link by its label only' do
    link = "[moon notes](https://example.com/#{'a' * 80})"
    expect(hits("## Rules\n- kld: #{'x' * 184} #{link}\n")).to eq([])
  end

  it 'states the shipped limit of todo and rules' do
    expect(described_class.rule(Eli::Local::Rules.new))
      .to eq(
        '- A row in Todo or Plans or Cards or Rules ' \
        'has 200 characters or fewer.'
      )
  end

  context 'with a section that has no chars' do
    let(:rules) { Object.new }
    let(:row) { Object.new }

    before do
      stub(rules).bulleted { { '## Rules' => { 'mark' => '-' } } }
      stub(row).ruled? { true }
      stub(row).owner { '## Rules' }
    end

    it 'leaves a row of any length' do
      expect(described_class.new(rules).hits([row])).to eq([])
    end
  end

  it 'states each limit when todo and rules differ' do
    user = { 'sections' => { 'Todo' => { 'bullets' => { 'chars' => 150 } } } }
    template = Eli::Template.new('local', Eli::Local::Rules, user)
    rules = Eli::Local::Rules.new(template)

    expect(described_class.rule(rules))
      .to eq(
        '- A row in Todo has 150 characters or fewer. ' \
          'A row in Plans or Cards or Rules has 200 characters or fewer.'
      )
  end

  let(:nested) { "## Rules\n- kld: main lane\n  - sol: #{'x' * 300}\n" }
  let(:plan) { "## Riley\n## Plans\n- d: plans/moon/#{'a' * 300}.md\n" }

  it 'flags a plans row over 200 characters at its line' do
    expect(hits(plan))
      .to eq([[3, 'local/linelen', 'over 200 characters, cut 117']])
  end

  it 'leaves a nested row out of the rules' do
    expect(hits(nested)).to eq([])
  end

  it 'flags a cards row of 201 characters at its line' do
    expect(hits("## Cards\n- 7: #{'x' * 198}\n"))
      .to eq([[2, 'local/linelen', 'over 200 characters, cut 1']])
  end
end
