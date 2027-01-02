require_relative '../../spec_helper'

module Eli
  module Config
    RSpec.describe Keys do
      let(:mixed) { { 'sections' => 1, 'foo' => 2, 'patterns' => {} } }
      let(:bad) { { 'bullet' => 'x', 'sections' => 1 } }
      let(:kinds) do
        [[:number, 1], [:mark, '*'], [:names, [1]], [:map, nil]]
          .map { |kind, value| described_class.valid?(kind, value) }
      end
      let(:ctor) { { 'constructor' => 1 } }
      let(:limits) do
        [0, 1, 2.5, -1].map { |n| described_class.valid?(:number, n) }
      end
      let(:floats) { { 'a' => 1.0, 'b' => [2.5] } }
      let(:moon) { { 'branches' => 'moon' } }

      it 'lists unknown keys and skips patterns' do
        expect(described_class.unknown(mixed)).to eq(['foo'])
      end

      it 'lists known keys with a bad value' do
        expect(described_class.invalid(bad)).to eq({ 'bullet' => 'x' })
      end

      it 'checks each value kind' do
        expect(kinds).to eq([true, true, false, true])
      end

      it 'names constructor as an unknown key' do
        expect(described_class.unknown(ctor)).to eq(['constructor'])
      end

      it 'knows branches as a key' do
        expect(described_class.unknown({ 'branches' => ['mars'] })).to eq([])
      end

      it 'flags branches that is a string' do
        expect(described_class.invalid(moon)).to eq(moon)
      end

      it 'knows global as a key' do
        expect(described_class.unknown({ 'global' => {} })).to eq([])
      end

      it 'knows local as a key' do
        expect(described_class.unknown({ 'local' => {} })).to eq([])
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
        expect(limits).to eq([true, true, false, false])
      end

      it 'turns a whole float limit into an integer' do
        expect(described_class.plain('sections' => 2.0)).to eql('sections' => 2)
      end

      it 'writes json with whole floats as integers' do
        expect(described_class.json(floats)).to eq('{"a":1,"b":[2.5]}')
      end

      it 'gives nil for infinity' do
        expect(described_class.whole(1.0 / 0)).to eq(nil)
      end

      it 'gives nil for minus infinity' do
        expect(described_class.whole(-1.0 / 0)).to eq(nil)
      end

      it 'gives nil for nan' do
        expect(described_class.whole(0.0 / 0)).to eq(nil)
      end
    end
  end
end
