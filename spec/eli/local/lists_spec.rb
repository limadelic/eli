RSpec.describe Eli::Local::Lists do
  def listed
    described_class::LISTS.values.flatten.uniq
  end

  it 'lists every scan check but bullet, which has no rule text' do
    expect(Eli::Local::Scan::CHECKS - listed)
      .to eq([Eli::Local::Checks::Row::Bullet])
  end

  it 'lists plans in fork only' do
    lists = described_class::LISTS
      .select { |_, checks| checks.include?(Eli::Local::Checks::Plans) }

    expect(lists.keys).to eq(%w[fork])
  end

  it 'lists the role check in core, fork and local' do
    lists = described_class::LISTS
      .select { |_, checks| checks.include?(Eli::Local::Checks::Role) }

    expect(lists.keys).to eq(%w[core fork local])
  end
end
