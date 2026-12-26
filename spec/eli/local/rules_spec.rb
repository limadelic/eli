RSpec.describe Eli::Local::Rules do
  it 'accepts the local template' do
    expect { Eli::Template.new('local', described_class) }.not_to raise_error
  end

  it 'reads the bullets of the todo and rules sections' do
    expect(described_class.new.bulleted)
      .to eq(
        '## Todo' => { 'mark' => '-', 'max' => 10, 'chars' => 200 },
        '## Plans' => { 'mark' => '-', 'max' => 10, 'chars' => 200 },
        '## Cards' => { 'mark' => '-', 'max' => 10, 'chars' => 200 },
        '## Rules' => { 'mark' => '-', 'max' => 50, 'chars' => 200 }
      )
  end

  it 'reads the words of a key' do
    expect(described_class.new.words).to eq(3)
  end

  it 'reads the swears' do
    expect(described_class.new.swears.size).to eq(22)
  end
end
