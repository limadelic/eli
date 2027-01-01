require_relative '../../spec_helper'

module Eli
  module Config
    RSpec.describe Fault do
      subject(:text) { described_class.new(data, shape, path).text }

      let(:shape) do
        {
          'lines' => :number, 'mark' => :text, 'bullets' => { 'max' => :number }
        }
      end
      let(:path) { nil }

      context 'with a key that is not in the shape' do
        let(:data) { { 'moon' => 1 } }
        let(:want) { 'moon: unknown key' }

        it('says the key is unknown') { expect(text).to eq(want) }
      end

      context 'with a value of the wrong kind' do
        let(:data) { { 'lines' => 'ten' } }
        let(:want) { 'lines: wants a number' }

        it('says the value wants a number') { expect(text).to eq(want) }
      end

      context 'with a wrong value in a nested map' do
        let(:data) { { 'bullets' => { 'max' => 'ten' } } }
        let(:want) { 'bullets.max: wants a number' }

        it('says the nested path wants a number') { expect(text).to eq(want) }
      end

      context 'with no fault' do
        let(:data) { { 'lines' => 10 } }

        it('says nothing') { expect(text).to be_nil }
      end
    end
  end
end
