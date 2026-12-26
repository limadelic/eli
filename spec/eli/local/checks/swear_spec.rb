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
end
