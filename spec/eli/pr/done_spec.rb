RSpec.describe Eli::Pr::Done do
  def done(files, added)
    diff = instance_double(Eli::Pr::Diff, files: files, added: added)

    described_class.new(%w[main done], diff).lines
  end

  it 'is clean at 100 files' do
    expect(done(100, 0)).to eq([])
  end

  it 'reports 101 files over the max' do
    expect(done(101, 0)).to eq(['pr/size done has 101 files, max is 100'])
  end

  it 'is clean at 5000 lines' do
    expect(done(1, 5000)).to eq([])
  end

  it 'reports 5001 lines over the max' do
    expect(done(1, 5001)).to eq(['pr/size done has 5001 lines, max is 5000'])
  end

  it 'is clean at 51 files' do
    expect(done(51, 0)).to eq([])
  end

  it 'is clean at 2001 lines' do
    expect(done(1, 2001)).to eq([])
  end

  it 'reports 50 files under the min' do
    expect(done(50, 50))
      .to eq(
        [
          'pr/size done has 50 files and 50 lines, ' \
                        'min is over 50 files or over 2000 lines'
        ]
      )
  end

  it 'reports 2000 lines under the min' do
    expect(done(1, 2000))
      .to eq(
        [
          'pr/size done has 1 files and 2000 lines, ' \
                        'min is over 50 files or over 2000 lines'
        ]
      )
  end

  it 'flags a done of 18 files and 225 lines' do
    expect(done(18, 225))
      .to eq(
        [
          'pr/size done has 18 files and 225 lines, ' \
                        'min is over 50 files or over 2000 lines'
        ]
      )
  end

  it 'is clean with no difference from main' do
    expect(done(0, 0)).to eq([])
  end

  it 'is clean with no done' do
    diff = instance_double(Eli::Pr::Diff, files: 18, added: 225)

    expect(described_class.new(%w[main wip], diff).lines).to eq([])
  end
end
