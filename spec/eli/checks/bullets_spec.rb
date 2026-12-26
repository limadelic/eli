RSpec.describe Eli::Checks::Bullets do
  def faults(text, rules)
    regions = Eli::Md::Document.new(text).regions
    found = regions.flat_map do |region|
      described_class.new(region, rules).faults
    end
    found.map { |fault| [fault.line, fault.region, fault.text] }
  end

  it 'gives no faults with no keys' do
    expect(faults("# Mars\n* a\n", {})).to eq([])
  end

  it 'gives a fault for each bullet with another mark' do
    expect(faults("# Mars\n- a\n* b\n+ c\n", { 'mark' => '-' }))
      .to eq([[3, 'Mars', 'mark * is not -'], [4, 'Mars', 'mark + is not -']])
  end

  it 'does not check the mark when the key is absent' do
    expect(faults("# Mars\n* a\n", { 'max' => 7 })).to eq([])
  end

  it 'gives no fault at the max' do
    expect(faults("# Mars\n" + "- a\n" * 7, { 'max' => 7 })).to eq([])
  end

  it 'gives one fault on the first bullet over the max of a region' do
    expect(faults("# Mars\n" + "- a\n" * 8, { 'max' => 7 }))
      .to eq([[9, 'Mars', 'bullets 8 > 7']])
  end

  it 'counts the bullets of each region on its own' do
    text = "# Mars\n" + "- a\n" * 7 + "# Moon\n" + "- a\n" * 7
    expect(faults(text, { 'max' => 7 })).to eq([])
  end

  it 'counts only the bullets of the top depth' do
    expect(faults("# Mars\n- a\n" + "  - b\n" * 10, { 'max' => 7 })).to eq([])
  end

  it 'leaves the name out of a region with no name' do
    expect(faults("- a\n" * 8, { 'max' => 7 }))
      .to eq([[8, nil, 'bullets 8 > 7']])
  end

  it 'gives a fault for a bullet over the chars' do
    expect(faults("# Mars\n- #{'a' * 256}\n", { 'chars' => 255 }))
      .to eq([[2, 'Mars', 'chars 256 > 255']])
  end

  it 'counts the chars of the text without the mark' do
    expect(faults("# Mars\n- #{'a' * 255}\n", { 'chars' => 255 })).to eq([])
  end

  it 'gives no fault for bullets with the mark within the chars' do
    text = "# Mars\n- a\n- #{'a' * 255}\n"
    expect(faults(text, { 'mark' => '-', 'chars' => 255 })).to eq([])
  end
end
