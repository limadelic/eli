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

  it 'takes a name list of strings' do
    expect(described_class.valid?(:names, ['sol'])).to be true
  end

  it 'takes a map of settings' do
    expect(described_class.valid?(:map, { 'lines' => 1 })).to be true
  end

  it 'takes a limit only as a whole number from 0 up' do
    values = [0, 1, 2.5, -1]
    expect(values.map { |value| described_class.valid?(:number, value) })
      .to eq([true, true, false, false])
  end

  it 'writes json with whole floats as integers' do
    expect(described_class.json({ 'a' => 1.0, 'b' => [2.5] }))
      .to eq('{"a":1,"b":[2.5]}')
  end

  it 'writes a non-finite float as null' do
    expect(described_class.json(Float::NAN)).to eq('null')
  end
end
