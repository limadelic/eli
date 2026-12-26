RSpec.describe Eli::Local::Key do
  it 'is not a key for a riley quote line with a colon' do
    text = '- "Keep the main thing first, and the lanes: it is the riley."'

    expect(described_class.of(text)).to be_nil
  end
end
