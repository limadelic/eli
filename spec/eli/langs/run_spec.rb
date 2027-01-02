module Eli
  module Langs
    RSpec.describe Run do
      Disk = Config::Disk
      Git = Pr::Git

      subject(:run) { described_class.new(argv, '/dir') }

      let(:argv) { [] }
      let(:perl) { 'perl' }
      let(:name) { 'a.md' }
      let(:files) { [name] }
      let(:text) { "clean\n" }
      let(:link) { false }
      let(:repo_ok) { true }
      let(:repo) { Object.new }
      let(:found) { "a.md:1 perl, write it in ruby\n" }
      let(:warned) { '' }

      before do
        stub(Disk).file?(anything) { false }
        stub(repo).repo? { repo_ok }
        stub(repo).tracked { files }
        stub(Git).new('/dir') { repo }
        stub(Disk).directory?('/dir') { true }
        stub(Disk).file?("/dir/#{name}") { true }
        stub(Disk).symlink?("/dir/#{name}") { link }
        stub(Disk).bytes("/dir/#{name}") { text }
        stub(Disk).readable?("/dir/#{name}") { true }
        stub(Disk).exist?("/dir/#{name}") { true }
      end

      context 'with a clean file' do
        it('returns 0') { expect(run.code).to eq(0) }
        it { expect { run.code }.not_to output.to_stderr }
      end

      context 'with no tracked file' do
        let(:files) { [] }
        let(:warned) { "nothing to check in .\n" }

        it { expect { run.code }.to output(warned).to_stderr }
        it('returns 0') { expect(run.code).to eq(0) }
      end

      context 'with a perl line' do
        let(:text) { "#{perl} -e 1\n" }

        it { expect { run.code }.to output(found).to_stdout }
        it('returns 1') { expect(run.code).to eq(1) }
      end

      context 'with a python file' do
        let(:name) { 'run.py' }
        let(:found) { "run.py:1 python, write it in ruby\n" }

        it { expect { run.code }.to output(found).to_stdout }
      end

      context 'with bytes that are not UTF-8' do
        let(:text) { "\xFF #{perl} -e 1\n".b }

        it { expect { run.code }.to output(found).to_stdout }
      end

      context 'with a binary file' do
        let(:text) { "#{perl} -e 1\0\n" }

        it('returns 0') { expect(run.code).to eq(0) }
      end

      context 'with a link' do
        let(:text) { "#{perl} -e 1\n" }
        let(:link) { true }

        it('returns 0') { expect(run.code).to eq(0) }
      end

      context 'with a dead link beside a finding' do
        let(:files) { ['bad.sh', name] }
        let(:text) { "#{perl} -e 1\n" }
        let(:shown) { "bad.sh cannot be read, its link is dead\n" }

        before do
          stub(Disk).lost? { |path| path == '/dir/bad.sh' }
          mock(Disk).unread('bad.sh', '/dir/bad.sh') do
            'bad.sh cannot be read, its link is dead'
          end
        end

        it { expect { run.code }.to output(found).to_stdout }
        it { expect { run.code }.to output(shown).to_stderr }
        it('returns 2') { expect(run.code).to eq(2) }
      end

      context 'with a file in a closed folder beside a finding' do
        let(:files) { ['locked.sh', name] }
        let(:text) { "#{perl} -e 1\n" }
        let(:shown) { "locked.sh cannot be read, check its permissions\n" }

        before do
          stub(Disk).lost? { |path| path == '/dir/locked.sh' }
          mock(Disk).unread('locked.sh', '/dir/locked.sh') do
            'locked.sh cannot be read, check its permissions'
          end
          stub(Disk).symlink?('/dir/locked.sh') { false }
          stub(Disk).directory?('/dir/locked.sh') { false }
        end

        it { expect { run.code }.to output(found).to_stdout }
        it { expect { run.code }.to output(shown).to_stderr }
        it('returns 2') { expect(run.code).to eq(2) }
      end

      context 'with a file that cannot be read' do
        let(:text) { "#{perl} -e 1\n" }

        before do
          stub(Disk).readable?("/dir/#{name}") { false }
          stub(Disk).directory?("/dir/#{name}") { false }
        end

        it('returns 2') { expect(run.code).to eq(2) }
      end

      context 'with a path that is no repo' do
        let(:repo_ok) { false }
        let(:warned) { "not a git repo: ., run eli in a git repo\n" }

        it { expect { run.code }.to output(warned).to_stderr }
        it('returns 1') { expect(run.code).to eq(1) }
      end

      context 'with a missing path' do
        let(:argv) { ['nope'] }
        let(:warned) { "no file nope, check the path\n" }

        before do
          stub(Disk).directory?('/dir/nope') { false }
          stub(Disk).symlink?('/dir/nope') { false }
        end

        it { expect { run.code }.to output(warned).to_stderr }
        it('returns 2') { expect(run.code).to eq(2) }
      end

      context 'with a file by name in a closed folder' do
        let(:argv) { ['locked/bad.sh'] }
        let(:warned) { "locked/bad.sh cannot be read, check its permissions\n" }

        before do
          stub(Disk).file?('/dir/locked/bad.sh') { false }
          stub(Disk).directory?('/dir/locked/bad.sh') { false }
          stub(Disk).symlink?('/dir/locked/bad.sh') { false }
          stub(Disk).lost?('/dir/locked/bad.sh') { true }
          mock(Disk).unread('locked/bad.sh', '/dir/locked/bad.sh') do
            'locked/bad.sh cannot be read, check its permissions'
          end
        end

        it { expect { run.code }.to output(warned).to_stderr }
        it('returns 2') { expect(run.code).to eq(2) }
      end

      context 'with two paths' do
        let(:argv) { %w[a b] }
        let(:warned) { "usage: eli langs [PATH]\n" }

        it { expect { run.code }.to output(warned).to_stderr }
      end

      context 'with a python file in capitals' do
        let(:name) { 'UP.PY' }
        let(:found) { "UP.PY:1 python, write it in ruby\n" }

        it { expect { run.code }.to output(found).to_stdout }
      end

      context 'with a binary python file' do
        let(:name) { 'run.py' }
        let(:text) { "x\0" }
        let(:found) { "run.py:1 python, write it in ruby\n" }

        it { expect { run.code }.to output(found).to_stdout }
      end

      context 'with a file in a folder as the path' do
        let(:argv) { ['nested/n.sh'] }
        let(:name) { 'nested/n.sh' }
        let(:found) { "nested/n.sh:1 perl, write it in ruby\n" }
        let(:text) { "#{perl} -e 1\n" }

        before do
          stub(Git).new('/dir/nested') { repo }
        end

        it { expect { run.code }.to output(found).to_stdout }
      end

      context 'with a file as the path' do
        let(:argv) { ['a.md'] }
        let(:text) { "#{perl} -e 1\n" }

        it { expect { run.code }.to output(found).to_stdout }
        it('returns 1') { expect(run.code).to eq(1) }
      end

      context 'with a file in no repo' do
        let(:argv) { ['a.md'] }
        let(:repo_ok) { false }
        let(:warned) { "not a git repo: a.md, run eli in a git repo\n" }

        it { expect { run.code }.to output(warned).to_stderr }
        it('returns 1') { expect(run.code).to eq(1) }
      end
    end
  end
end
