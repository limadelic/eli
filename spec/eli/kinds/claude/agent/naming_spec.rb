require_relative '../../../../spec_helper'

module Eli
  module Kinds
    module Claude
      module Agent
        RSpec.describe Naming do
          subject(:naming) { described_class.new(doc) }

          let(:doc) { Object.new }
          let(:value) { 'mars' }
          let(:lines) { naming.faults.map { |fault| [fault.line, fault.text] } }

          before do
            stub(doc).value('name') { value }
            stub(doc).line('name') { 2 }
          end

          context 'with a colon' do
            let(:value) { 'mars:sol' }

            it 'reports it at the name line' do
              expect(lines).to eq([[2, 'name mars:sol has a colon']])
            end
          end

          context 'with a colon after a dash' do
            let(:value) { 'mars:-sol' }

            it 'reports the colon only' do
              expect(lines).to eq([[2, 'name mars:-sol has a colon']])
            end
          end

          context 'with a dash at the start' do
            let(:value) { '-mars' }

            it 'reports it starts with a dash' do
              expect(lines).to eq([[2, 'name -mars starts with a dash']])
            end
          end

          context 'with a dot' do
            let(:value) { 'mars.sol' }

            it 'accepts it' do
              expect(lines).to eq([])
            end
          end

          context 'with a number' do
            let(:value) { '42' }

            it 'accepts it' do
              expect(lines).to eq([])
            end
          end

          context 'with no name' do
            let(:value) { '' }

            it 'leaves the missing name to the field' do
              expect(lines).to eq([])
            end
          end
        end
      end
    end
  end
end
