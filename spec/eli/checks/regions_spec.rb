RSpec.describe Eli::Checks::Regions do
  def faults(text, rules)
    document = Eli::Md::Document.new(text)
    found = described_class.new(document, rules).faults
    found.map { |fault| [fault.line, fault.region, fault.text] }
  end

  let(:rules) { { 'Mars' => nil, 'Moon' => nil, 'Sol' => nil } }

  it 'gives no faults for headings in the list' do
    expect(faults("# Mars\n## Sol\n", rules)).to eq([])
  end

  it 'gives a fault on the line of a heading that is not a region' do
    expect(faults("# Mars\n- a\n\n# Pluto\n", rules))
      .to eq([[4, nil, 'Pluto is not a region']])
  end

  it 'gives a fault for a required region the file does not have' do
    rules = { 'Mars' => { 'required' => true }, 'Moon' => nil }
    expect(faults("# Moon\n", rules)).to eq([[1, nil, 'Mars is missing']])
  end

  it 'gives no fault for a required region the file has' do
    rules = { 'Mars' => { 'required' => true } }
    expect(faults("# Mars\n", rules)).to eq([])
  end

  it 'matches a heading to a region without case' do
    rules = { 'Mars' => { 'required' => true } }
    expect(faults("# MARS\n", rules)).to eq([])
  end

  it 'prints a heading as the file writes it' do
    expect(faults("# PLUTO\n", rules))
      .to eq([[1, nil, 'PLUTO is not a region']])
  end

  it 'gives no fault for bullets before the first heading' do
    expect(faults("- a\n# Mars\n- b\n", rules)).to eq([])
  end

  it 'reads a region named by a number or true as text' do
    expect(faults("# 1\n# true\n", { '1' => nil, 'true' => nil })).to eq([])
  end
end
