module Eli
  module Config
    RSpec.describe Disk do
      describe 'on a stubbed disk' do
        let(:readable) { true }
        let(:executable) { true }

        before do
          stub(File).exist?('moon/a.md') { true }
          stub(File).exist?('moon/b.md') { false }
          stub(File).exist?('moon') { true }
          stub(File).readable?('moon/a.md') { readable }
          stub(File).directory?('moon/a.md') { false }
          stub(File).directory?('moon') { true }
          stub(File).file?('moon/a.md') { true }
          stub(File).file?('moon') { false }
          stub(File).executable?('moon/a.md') { executable }
          stub(File).symlink?('moon/b.md') { true }
          stub(File).exist?('moon/c.md') { false }
          stub(File).symlink?('moon/c.md') { false }
          stub(File).symlink?('moon/a.md') { false }
          stub(Dir).children('moon') { %w[a.md b.md] }
        end

        it 'a dangling link is dead' do
          expect(described_class.dead?('moon/b.md')).to eq(true)
        end

        it 'a file that is there is not dead' do
          expect(described_class.dead?('moon/a.md')).to eq(false)
        end

        it 'a missing path that is not a link is not dead' do
          expect(described_class.dead?('moon/c.md')).to eq(false)
        end

        it 'a file that is there is present' do
          expect(described_class.present?('moon/a.md')).to eq(true)
        end

        it 'a dangling link is present' do
          expect(described_class.present?('moon/b.md')).to eq(true)
        end

        it 'a missing path is not present' do
          expect(described_class.present?('moon/c.md')).to eq(false)
        end

        context 'with a path that is not readable' do
          let(:readable) { false }

          it 'an executable path is executable' do
            expect(described_class.executable?('moon/a.md')).to eq(true)
          end

          it 'a path that is not readable is not readable' do
            expect(described_class.readable?('moon/a.md')).to eq(false)
          end
        end

        context 'with a path that is not executable' do
          let(:executable) { false }

          it 'a readable path is readable' do
            expect(described_class.readable?('moon/a.md')).to eq(true)
          end

          it 'a path that is not executable is not executable' do
            expect(described_class.executable?('moon/a.md')).to eq(false)
          end
        end

        it 'a folder is a directory' do
          expect(described_class.directory?('moon')).to eq(true)
        end

        it 'a file is not a directory' do
          expect(described_class.directory?('moon/a.md')).to eq(false)
        end

        it 'a folder exists' do
          expect(described_class.exist?('moon')).to eq(true)
        end

        it 'a folder is not a file' do
          expect(described_class.file?('moon')).to eq(false)
        end

        it 'a dangling link is a symlink' do
          expect(described_class.symlink?('moon/b.md')).to eq(true)
        end

        it 'lists the names in a folder' do
          expect(described_class.children('moon')).to eq(%w[a.md b.md])
        end

        it 'lists no names in a path with a NUL' do
          expect(described_class.children("moon/a\0b")).to eq([])
        end

        it 'a file that is there is a file' do
          expect(described_class.file?('moon/a.md')).to eq(true)
        end

        it 'an existing path exists' do
          expect(described_class.exist?('moon/a.md')).to eq(true)
        end

        it 'a missing path does not exist' do
          expect(described_class.exist?('moon/b.md')).to eq(false)
        end

        it 'a path with a NUL does not exist' do
          expect(described_class.exist?("moon/a\0b")).to eq(false)
        end

        it 'a path with a NUL is not readable' do
          expect(described_class.readable?("moon/a\0b")).to eq(false)
        end

        it 'a path with a NUL is not executable' do
          expect(described_class.executable?("moon/a\0b")).to eq(false)
        end

        it 'a path with a NUL is not a symlink' do
          expect(described_class.symlink?("moon/a\0b")).to eq(false)
        end

        it 'a path with a NUL is not a directory' do
          expect(described_class.directory?("moon/a\0b")).to eq(false)
        end
      end
    end
  end
end
