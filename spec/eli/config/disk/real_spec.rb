module Eli
  module Config
    RSpec.describe Disk do
      describe 'real' do
        let(:real) { described_class.real(path) }

        before do
          stub(File).exist?('/moon/a.md') { true }
          stub(File).realpath('/moon/a.md') { '/sun/a.md' }
          stub(File).exist?('/moon/b.md') { false }
        end

        context 'with a path that exists' do
          let(:path) { '/moon/a.md' }

          it 'gives the realpath' do
            expect(real).to eq(Pathname('/sun/a.md'))
          end
        end

        context 'with a path that does not exist' do
          let(:path) { '/moon/b.md' }

          it 'gives the path as it is' do
            expect(real).to eq(Pathname('/moon/b.md'))
          end
        end

        it 'gives a path with a NUL as it is' do
          expect(described_class.real("/moon/a\0b")).to eq("/moon/a\0b")
        end
      end
    end
  end
end
