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

      describe 'home and cwd in a locale without UTF-8' do
        let(:accent) { "/moon/ni\u00f1o".b.force_encoding('US-ASCII') }

        before do
          stub(Dir).home { accent }
          stub(Dir).pwd { accent }
        end

        it('gives the home dir as UTF-8') do
          expect(described_class.home.encoding).to eq(Encoding::UTF_8)
        end

        it('gives the cwd as UTF-8') do
          expect(described_class.cwd.encoding).to eq(Encoding::UTF_8)
        end
      end

      describe 'expand a relative path' do
        let(:name) { "ni\u00f1o/a.md" }

        before { stub(Dir).pwd { '/moon' } }

        it 'expands it against the cwd' do
          expect(described_class.expand(name)).to eq("/moon/#{name}")
        end
      end

      describe 'names in a folder in a locale without UTF-8' do
        let(:name) { "ni\u00f1o".b.force_encoding('US-ASCII') }

        before { stub(Dir).children('moon') { [name] } }

        it 'gives the names as UTF-8' do
          expect(described_class.children('moon')).to eq(["ni\u00f1o"])
        end
      end

      describe 'blind' do
        subject(:blind) { described_class.blind?('moon/a.md') }

        context 'when the folder cannot be searched' do
          before { stub(File).stat('moon/a.md') { raise Errno::EACCES } }

          it('is blind') { expect(blind).to eq(true) }
        end

        context 'when the file is not there' do
          before { stub(File).stat('moon/a.md') { raise Errno::ENOENT } }

          it('is not blind') { expect(blind).to eq(false) }
        end

        context 'when the folder is not a folder' do
          before { stub(File).stat('moon/a.md') { raise Errno::ENOTDIR } }

          it('is not blind') { expect(blind).to eq(false) }
        end

        context 'when the folder gives another error' do
          before { stub(File).stat('moon/a.md') { raise Errno::EPERM } }

          it('is blind') { expect(blind).to eq(true) }
        end

        context 'when the folder gives an input error' do
          before { stub(File).stat('moon/a.md') { raise Errno::EIO } }

          it('is blind') { expect(blind).to eq(true) }
        end
      end

      describe 'absent' do
        subject(:absent) { described_class.absent('moon.md', 'moon.md', words) }

        let(:words) { nil }
        let(:closed) { 'moon.md cannot be read, check its permissions' }

        before { stub(File).stat('moon.md') { raise Errno::ENOENT } }

        it 'says no file is there, and to check the path' do
          expect(absent).to eq('no file moon.md, check the path')
        end

        context 'when the folder cannot be searched' do
          before { stub(File).stat('moon.md') { raise Errno::EACCES } }

          it 'says it cannot be read, and to check its permissions' do
            expect(absent).to eq(closed)
          end
        end

        context 'when the link is dead' do
          before do
            stub(File).symlink?('moon.md') { true }
            stub(File).exist?('moon.md') { false }
          end

          it 'says its link is dead' do
            expect(absent).to eq('moon.md cannot be read, its link is dead')
          end
        end

        context 'when the folder gives another error' do
          before { stub(File).stat('moon.md') { raise Errno::EPERM } }

          it('says it cannot be read instead') { expect(absent).to eq(closed) }
        end

        context 'when the caller gives its own words' do
          let(:words) { 'no global yet' }

          it('gives them') { expect(absent).to eq('no global yet') }

          context 'when the folder cannot be searched' do
            before { stub(File).stat('moon.md') { raise Errno::EACCES } }

            it('says it cannot be read instead') do
              expect(absent).to eq(closed)
            end
          end
        end
      end

      describe 'cause of an unreadable path' do
        subject(:unread) { described_class.unread('moon/a.md', 'moon/a.md') }

        let(:closed) { 'moon/a.md cannot be read, check its permissions' }

        before { stub(File).stat('moon/a.md') { raise error } }

        context 'with a link loop in a parent' do
          let(:error) { Errno::ELOOP }

          it('says its link is dead') do
            expect(unread).to eq('moon/a.md cannot be read, its link is dead')
          end
        end

        context 'with a name too long' do
          let(:error) { Errno::ENAMETOOLONG }
          let(:text) do
            'moon/a.md cannot be read, it has a name too long for a file'
          end

          it('says the name is too long') { expect(unread).to eq(text) }
        end

        context 'with an input error' do
          let(:error) { Errno::EIO }

          it('says to check the disk') do
            expect(unread).to eq('moon/a.md cannot be read, check the disk')
          end
        end

        context 'with no access' do
          let(:error) { Errno::EACCES }

          it('says to check its permissions') do
            expect(unread).to eq(closed)
          end
        end

        context 'with no permission' do
          let(:error) { Errno::EPERM }

          it('says to check its permissions') do
            expect(unread).to eq(closed)
          end
        end
      end

      describe 'a name that is not UTF-8' do
        let(:name) { "bad\xFF.md".dup.force_encoding('UTF-8') }
        let(:path) { "moon/bad\uFFFD.md" }
        let(:line) { "#{path} cannot be read, its name is not UTF-8" }

        before { stub(Dir).children('moon') { [name] } }

        it 'lists it with the bad byte as a mark' do
          expect(described_class.children('moon')).to eq(["bad\uFFFD.md"])
        end

        context 'when no file is there by that name' do
          before { stub(File).exist?(path) { false } }

          it('is unnamed') { expect(described_class.unnamed?(path)).to be true }

          it 'says its name is not UTF-8' do
            expect(described_class.unread(path, path)).to eq(line)
          end

          it 'says its name is not UTF-8 when absent' do
            expect(described_class.absent(path, path)).to eq(line)
          end
        end

        context 'when a file is there by that name' do
          before { stub(File).exist?(path) { true } }

          let(:got) { described_class.unnamed?(path) }

          it('is not unnamed') { expect(got).to be false }
        end
      end

      describe 'unnamed' do
        before { dont_allow(File).exist? }

        let(:got) { described_class.unnamed?('moon/a.md') }

        it('is not unnamed') { expect(got).to be false }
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

      describe 'unread' do
        subject(:unread) { described_class.unread('moon.md', 'moon.md') }

        let(:link) { false }
        let(:exist) { true }
        let(:folder) { false }
        let(:open) { true }

        before do
          stub(File).symlink?('moon.md') { link }
          stub(File).exist?('moon.md') { exist }
          stub(File).directory?('moon.md') { folder }
          stub(File).readable?('moon.md') { open }
          stub(File).executable?('moon.md') { open }
          stub(File).stat('moon.md') { raise Errno::ENOENT }
        end

        it 'says to check the disk when nothing else is known' do
          expect(unread).to eq('moon.md cannot be read, check the disk')
        end

        context 'that cannot be read' do
          let(:open) { false }
          let(:text) { 'moon.md cannot be read, check its permissions' }

          before { stub(File).stat('moon.md') { true } }

          it 'says to check the permissions' do
            expect(unread).to eq(text)
          end
        end

        context 'with a dead link' do
          let(:link) { true }
          let(:exist) { false }

          it('says the link is dead') do
            expect(unread).to eq('moon.md cannot be read, its link is dead')
          end
        end

        context 'with a folder' do
          let(:folder) { true }

          it('says it is a folder') do
            expect(unread).to eq('moon.md cannot be read, it is a folder')
          end

          context 'that cannot be opened' do
            let(:open) { false }
            let(:text) { 'moon.md cannot be read, check its permissions' }

            before { stub(File).stat('moon.md') { true } }

            it 'says to check the permissions' do
              expect(unread).to eq(text)
            end
          end
        end

        context 'when the folder gives an input error' do
          before { stub(File).stat('moon.md') { raise Errno::EIO } }

          it 'says to check the disk' do
            expect(unread).to eq('moon.md cannot be read, check the disk')
          end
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

      describe '.append' do
        context 'with a file that ends with a newline' do
          before do
            stub(File).file?('dsl.txt') { true }
            stub(File).binread('dsl.txt') { "a\n" }
          end

          it 'adds the line after it' do
            mock(File).write('dsl.txt', "b\n", mode: 'a')
            described_class.append('dsl.txt', "b\n")
          end
        end

        context 'with a file that does not end with a newline' do
          before do
            stub(File).file?('dsl.txt') { true }
            stub(File).binread('dsl.txt') { 'a' }
          end

          it 'starts a new line before the line' do
            mock(File).write('dsl.txt', "\nb\n", mode: 'a')
            described_class.append('dsl.txt', "b\n")
          end
        end

        context 'with an empty file' do
          before do
            stub(File).file?('dsl.txt') { true }
            stub(File).binread('dsl.txt') { '' }
          end

          it 'adds the line with no blank line before it' do
            mock(File).write('dsl.txt', "b\n", mode: 'a')
            described_class.append('dsl.txt', "b\n")
          end
        end

        context 'with no file' do
          before { stub(File).file?('dsl.txt') { false } }

          it 'adds the line to a new file' do
            mock(File).write('dsl.txt', "b\n", mode: 'a')
            described_class.append('dsl.txt', "b\n")
          end
        end
      end
    end
  end
end
