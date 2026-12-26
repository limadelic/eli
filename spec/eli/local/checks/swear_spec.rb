RSpec.describe Eli::Local::Checks::Swear do
  def hits(text)
    rows = Eli::Local::Rows.new(text).to_a
    described_class.new(Eli::Local::Rules.new).hits(rows).map do |hit|
      [hit.line, hit.id, hit.text]
    end
  end

  it 'leaves words inside other words' do
    text = <<~RULES
      ## Rules
      - moon: shitake
      - saturn: computation
      - comet: Scunthorpe
      - frank: disputa
    RULES
    expect(hits(text)).to eq([])
  end

  it 'flags a swear in capitals at its line, id and text' do
    expect(hits("## Rules\n- comet: SHIT\n"))
      .to eq([[2, 'local/swear', 'has a swear word, cut it']])
  end

  %w[sht wtf pinga pingas cojones].each do |word|
    it "flags #{word} as a swear word" do
      expect(hits("## Rules\n- comet: #{word}\n"))
        .to eq([[2, 'local/swear', 'has a swear word, cut it']])
    end
  end

  it 'leaves pingable, cojon and damn alone' do
    expect(hits("## Rules\n- comet: pingable cojon damn\n")).to eq([])
  end

  it 'flags a swear on a wrapped second line at the row line' do
    expect(hits("## Rules\n- moon: the wind is strong\n  pingas today\n"))
      .to eq([[2, 'local/swear', 'has a swear word, cut it']])
  end

  it 'flags a swear in code, a link label and bold at the row line' do
    text = "## Rules\n- comet: `shit`\n- sol: [shit](x)\n- mars: **shit**\n"
    expect(hits(text).map(&:first)).to eq([2, 3, 4])
  end

  it 'flags a swear on a deeper indented second line at the row line' do
    expect(hits("## Rules\n- moon: the wind\n    pingas today\n"))
      .to eq([[2, 'local/swear', 'has a swear word, cut it']])
  end

  context 'with no swears in the rules' do
    let(:rules) { Object.new }
    let(:row) { Object.new }

    before do
      stub(rules).swears { [] }
      stub(row).ruled? { true }
      stub(row).owner { '## Rules' }
    end

    it 'leaves a ruling with a swear word' do
      expect(described_class.new(rules).hits([row])).to eq([])
    end
  end

  it 'leaves a nested row out of the rules' do
    expect(hits("## Rules\n- mars: main lane\n  - sol: shit\n")).to eq([])
  end

  context 'with a swear word of the rules' do
    let(:rules) { Object.new }
    let(:row) { Object.new }

    before do
      stub(rules).swears { %w[moon] }
      stub(row).ruled? { true }
      stub(row).owner { '## Rules' }
      stub(row).whole { '- mars: moon' }
      stub(row).line { 2 }
    end

    it 'flags the word at its line' do
      expect(described_class.new(rules).hits([row]).map(&:line)).to eq([2])
    end
  end

  context 'with a swear word in capitals in the rules' do
    let(:rules) { Object.new }
    let(:row) { Object.new }

    before do
      stub(rules).swears { %w[FUCK] }
      stub(row).ruled? { true }
      stub(row).owner { '## Rules' }
      stub(row).whole { '- mars: fuck' }
      stub(row).line { 2 }
    end

    it 'flags the lowercase text at its line' do
      expect(described_class.new(rules).hits([row]).map(&:line)).to eq([2])
    end
  end
end
