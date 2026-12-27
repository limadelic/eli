require_relative '../../spec_helper'

RSpec.describe Eli::Settings::Keys do
  it 'lists unknown keys and skips patterns' do
    expect(
      described_class.unknown({ 'sections' => 1, 'foo' => 2, 'patterns' => {} })
    )
      .to eq(['foo'])
  end

  it 'lists known keys with a bad value' do
    expect(described_class.invalid({ 'bullet' => 'x', 'sections' => 1 }))
      .to eq({ 'bullet' => 'x' })
  end

  it 'checks each value kind' do
    expect(described_class.valid?(:number, 1)).to be true
    expect(described_class.valid?(:mark, '*')).to be true
    expect(described_class.valid?(:names, [1])).to be false
    expect(described_class.valid?(:map, nil)).to be true
  end

  it 'names constructor as an unknown rule' do
    expect(described_class.unknown({ 'constructor' => 1 }))
      .to eq(['constructor'])
  end

  it 'knows branches as a key' do
    expect(described_class.unknown({ 'branches' => ['mars'] })).to eq([])
  end

  it 'knows global as a key' do
    expect(described_class.unknown({ 'global' => {} })).to eq([])
  end

  {
    'null' => nil,
    'false' => false,
    'true' => true,
    'the text "7"' => '7',
    'a list' => ['warn', 'x'],
    'a map' => { 'a' => 1 }
  }.each do |name, value|
    it "takes no number that is #{name}" do
      expect(described_class.valid?(:number, value)).to be false
    end
  end

  { 'the number 5' => 5, 'a list' => ['*'] }.each do |name, value|
    it "takes no mark that is #{name}" do
      expect(described_class.valid?(:mark, value)).to be false
    end
  end

  {
    nil => 'null',
    false => 'false',
    true => 'true',
    '7' => '"7"',
    ['warn', 'x'] => '["warn","x"]',
    { 'a' => 1 } => '{"a":1}'
  }.each do |value, text|
    it "writes #{text} as json" do
      expect(described_class.json(value)).to eq(text)
    end
  end

  it 'takes a name list of strings' do
    expect(described_class.valid?(:names, ['sol'])).to be true
  end

  it 'takes a map of settings' do
    expect(described_class.valid?(:map, { 'lines' => 1 })).to be true
  end

  it 'takes a limit only as a whole number from 0 up' do
    expect([0, 1, 2.5, -1].map { |n| described_class.valid?(:number, n) })
      .to eq([true, true, false, false])
  end

  it 'turns a whole float limit into an integer' do
    expect(described_class.plain('sections' => 2.0)).to eql('sections' => 2)
  end

  it 'writes json with whole floats as integers' do
    expect(described_class.json({ 'a' => 1.0, 'b' => [2.5] }))
      .to eq('{"a":1,"b":[2.5]}')
  end

  it 'writes a non-finite float as null' do
    expect(described_class.json(Float::NAN)).to eq('null')
  end
end
