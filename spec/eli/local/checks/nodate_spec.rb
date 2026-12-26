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
end
