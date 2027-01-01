module Eli
  module Config
    RSpec.describe Disk do
      let(:cleaned) { described_class.clean('plans/moon/../cut.md') }

      it 'cleans a path with .. in it' do
        expect(cleaned).to eq('plans/cut.md')
      end

      it 'drops the trailing slash of a path' do
        expect(described_class.clean('plans/moon/')).to eq('plans/moon')
      end

      it 'gives false for a file with a NUL in the path' do
        expect(described_class.file?("plans/moon/a\0b.md")).to eq(false)
      end

      it 'finds a file name too long for the file system' do
        expect(described_class.long?('m' * 256)).to eq(true)
      end

      it 'finds a file name that fits the file system' do
        expect(described_class.long?('m' * 255)).to eq(false)
      end

      it 'joins the parts of a path with a slash' do
        expect(described_class.join('plans', 'moon')).to eq('plans/moon')
      end

      describe 'home and cwd' do
        before do
          stub(Dir).home { '/moon' }
          stub(Dir).pwd { '/sun' }
        end

        it('gives the home dir') { expect(described_class.home).to eq('/moon') }

        it('gives the cwd') { expect(described_class.cwd).to eq('/sun') }
      end

      describe 'cwd when the folder is gone' do
        before { stub(Dir).pwd { raise Errno::ENOENT } }

        it('gives no cwd') { expect(described_class.cwd).to eq(nil) }
      end

      it 'finds a NUL in a path' do
        expect(described_class.nul?("plans/a\0b.md")).to eq(true)
      end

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
        let(:why) { 'moon.md is not UTF-8' }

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

      describe 'same?' do
        before do
          stub(File).realpath('moon/a.md') { '/sun/a.md' }
          stub(File).realpath('/sun/a.md') { '/sun/a.md' }
          stub(File).realpath('moon/c.md') { '/sun/c.md' }
          stub(File).realpath('b') { raise Errno::ENOENT }
          stub(File).realpath('a') { 'a' }
        end

        it 'gives true for two paths to one file' do
          expect(described_class.same?('moon/a.md', '/sun/a.md')).to eq(true)
        end

        it 'gives false for two paths to two files' do
          expect(described_class.same?('moon/a.md', 'moon/c.md')).to eq(false)
        end

        context 'with a path that does not exist' do
          let(:same) { described_class.same?('b', 'a') }

          it 'raises' do
            expect { same }.to raise_error(Errno::ENOENT)
          end
        end
      end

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
          stub(Dir).children('moon') { %w[a.md b.md] }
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

        it 'joins parts with a NUL in them by a slash' do
          expect(described_class.join('moon', "/a\0b")).to eq("moon//a\0b")
        end

        it 'expands a path with a NUL as it is' do
          expect(described_class.expand("moon/a\0b")).to eq("moon/a\0b")
        end

        it 'expands a path against a base' do
          expect(described_class.expand('x', '/a')).to eq('/a/x')
        end

        it 'cleans a path with a NUL as it is' do
          expect(described_class.clean("moon/a\0/../b")).to eq("moon/a\0/../b")
        end

        it 'gives the basename of a path with a NUL as it is' do
          expect(described_class.basename("moon/a\0b")).to eq("moon/a\0b")
        end

        let(:dirname) { described_class.dirname("moon/a\0b/x.md") }

        it 'gives the dirname of a path with a NUL as it is' do
          expect(dirname).to eq("moon/a\0b/x.md")
        end

        it 'ascends a path with a NUL to nothing' do
          expect(described_class.ascend("moon/a\0b")).to eq([])
        end
      end
    end
  end
end
