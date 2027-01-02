module Eli
  module Config
    RSpec.describe Disk do
      describe 'bytes' do
        before { stub(File).binread('moon.md') { 'moon' } }

        it('reads bytes') do
          expect(described_class.bytes('moon.md')).to eq('moon')
        end
      end

      describe 'read' do
        subject(:read) { described_class.read(path) }

        let(:path) { 'moon.md' }
        let(:bytes) { "a\xFF\xFEb".b }
        let(:fixed) { "a\uFFFD\uFFFDb" }
        let(:why) { 'moon.md is not UTF-8, save it as UTF-8' }

        before { stub(File).binread(path) { bytes } }

        it('reads a mark in the middle') do
          expect(read).to eq(fixed)
        end

        context 'with a UTF-16 LE mark at the start' do
          let(:bytes) { "\uFEFFmoon".encode('UTF-16LE').b }

          it('raises') { expect { read }.to raise_error(Utf16, why) }
        end

        context 'with a UTF-16 BE mark at the start' do
          let(:bytes) { "\uFEFFmoon".encode('UTF-16BE').b }

          it('raises') { expect { read }.to raise_error(Utf16, why) }
        end
      end
    end
  end
end
