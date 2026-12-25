RSpec.describe Eli::Pr::Wip do
  def wip(names, files, added)
    diff = instance_double(Eli::Pr::Diff, files: files, added: added)

    described_class.new(names, diff).lines
  end

  it 'is clean at 100 files' do
    expect(wip(%w[main wip], 100, 0)).to eq([])
  end

  it 'reports 101 files with no done' do
    expect(wip(%w[main wip], 101, 0))
      .to eq(['pr/size wip has 101 files and no done'])
  end

  it 'is clean at 5000 lines' do
    expect(wip(%w[main wip], 1, 5000)).to eq([])
  end

  it 'reports 5001 lines with no done' do
    expect(wip(%w[main wip], 1, 5001))
      .to eq(['pr/size wip has 5001 lines and no done'])
  end

  it 'reports both caps in order' do
    expect(wip(%w[main wip], 101, 5050))
      .to eq(
        [
          'pr/size wip has 101 files and no done',
          'pr/size wip has 5050 lines and no done'
        ]
      )
  end

  it 'is clean with a done' do
    expect(wip(%w[main wip done], 101, 0)).to eq([])
  end

  it 'is clean with no wip' do
    expect(wip(%w[main], 101, 0)).to eq([])
  end
end
