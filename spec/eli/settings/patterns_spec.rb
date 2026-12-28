require_relative '../../spec_helper'

module Eli
  module Settings
    RSpec.describe Patterns do
      subject(:faults) { described_class.faults(block, maker) }

      let(:maker) { Object.new }
      let(:want) { [] }

      def reader(list)
        Object.new.tap { |item| stub(item).faults { list } }
      end

      context 'with no block' do
        let(:block) { nil }

        it('gives no faults') { expect(faults).to eq(want) }
      end

      context 'with a block that is not a map' do
        let(:block) { 5 }
        let(:want) { ['patterns: is not a map'] }

        it('gives one fault') { expect(faults).to eq(want) }
      end

      context 'with an entry that has no faults' do
        let(:block) { { 'duo' => { 'claude' => 'CLAUDE.md' } } }

        before { stub(maker).new('duo', block['duo']) { reader([]) } }

        it('gives no faults') { expect(faults).to eq(want) }
      end

      context 'with an entry that has a fault' do
        let(:block) { { 'duo' => { 'bogus' => 'x' } } }
        let(:want) { ['duo fault'] }

        before { stub(maker).new('duo', block['duo']) { reader(want) } }

        it('gives the fault of the entry') { expect(faults).to eq(want) }
      end

      context 'with two entries' do
        let(:block) { { 'duo' => { 'claude' => 'CLAUDE.md' }, 'moon' => {} } }
        let(:want) { ['duo fault', 'moon fault'] }

        before do
          stub(maker).new('duo', block['duo']) { reader(['duo fault']) }
          stub(maker).new('moon', block['moon']) { reader(['moon fault']) }
        end

        it('gives the faults in block order') { expect(faults).to eq(want) }
      end

      context 'with the default entry maker' do
        subject(:faults) { described_class.faults(block) }

        let(:block) { { 'duo' => { 'claude' => 5 } } }
        let(:want) { ['patterns: duo.claude is not a path'] }

        it('checks each entry with PatternEntry') { expect(faults).to eq(want) }
      end
    end
  end
end
