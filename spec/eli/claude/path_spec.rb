require_relative '../../spec_helper'

module Eli
  module Claude
    RSpec.describe Path do
      subject(:file) { described_class.file(path) }

      context 'with a plan file of a fork' do
        let(:path) { 'plans/mars/cut.md' }

        it('is plan') { expect(file).to eq(:plan) }
      end

      context 'with a plan file one folder too deep' do
        let(:path) { 'plans/mars/sub/cut.md' }

        it('is no kind') { expect(file).to be_nil }
      end

      context 'with a plan file with no fork folder' do
        let(:path) { 'plans/cut.md' }

        it('is no kind') { expect(file).to be_nil }
      end
    end
  end
end
