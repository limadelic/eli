module Eli
  RSpec.describe Cukes::Run do
    Disk = Config::Disk
    Utf16 = Config::Utf16
    Legible = Cukes::Legible
    Features = Cukes::Features
    Steps = Cukes::Dsl::Steps
    Finding = Output::Finding

    subject(:run) { described_class.new(argv, '/dir') }

    let(:argv) { [] }
    let(:steps_found) { [] }
    let(:steps_wide) { [] }
    let(:steps_unread) { [] }

    def steps_double(found, wide, unread)
      Object.new.tap do |object|
        stub(object).findings { found }
        stub(object).wide { wide }
        stub(object).unread { unread }
      end
    end

    before do
      stub(Steps).new('/dir', 'features') do
        steps_double(steps_found, steps_wide, steps_unread)
      end
      stub(Steps).new('/dir', 'a.feature') { steps_double([], [], []) }
      stub(Legible).new([]) { stub!.findings { [] } }
    end

    context 'with a missing path' do
      let(:argv) { ['nope'] }
      let(:missing) { "no file nope, check the path\n" }

      before do
        stub(Disk).exist?('/dir/nope') { false }
      end

      it 'names the missing path' do
        expect { run.code }.to output(missing).to_stderr
      end

      it('returns 2') { expect(run.code).to eq(2) }
    end

    context 'with no features folder' do
      let(:text) { 'no file features, give the folder of your .feature files' }

      before do
        stub(Disk).exist?('/dir/features') { false }
      end

      it 'asks for the folder of the features' do
        expect { run.code }.to output("#{text}\n").to_stderr
      end

      it('returns 2') { expect(run.code).to eq(2) }
    end

    context 'with two paths' do
      let(:argv) { %w[a.feature b.feature] }

      it 'names the usage' do
        expect { run.code }.to output("usage: eli cukes [PATH]\n").to_stderr
      end

      it('returns 1') { expect(run.code).to eq(1) }
    end

    context 'with one file as the path' do
      let(:argv) { ['a.feature'] }

      before do
        stub(Disk).exist?('/dir/a.feature') { true }
        stub(Disk).file?('/dir/a.feature') { true }
        stub(Disk).readable?('/dir/a.feature') { true }
        mock(Disk).read('/dir/a.feature') { 'Feature: Clean' }
      end

      it('reads only that file and returns 0') { expect(run.code).to eq(0) }
    end

    context 'with a feature that cannot be read' do
      let(:argv) { ['a.feature'] }
      let(:line) { "a.feature cannot be read, check its permissions\n" }

      before do
        stub(Disk).exist?('/dir/a.feature') { true }
        stub(Disk).file?('/dir/a.feature') { true }
        stub(Disk).readable?('/dir/a.feature') { false }
        mock(Disk).unread('a.feature', '/dir/a.feature') do
          'a.feature cannot be read, check its permissions'
        end
      end

      it 'names the file and returns 2' do
        expect { run.code }.to output(line).to_stderr
      end

      it('returns 2') { expect(run.code).to eq(2) }
    end

    context 'with skipped folders in the features folder' do
      before do
        stub(Disk).exist?('/dir/features') { true }
        stub(Disk).file?('/dir/features') { false }
        stub(Disk).readable?('/dir/features') { true }
        stub(Disk).executable?('/dir/features') { true }
        stub(Disk).children('/dir/features') do
          %w[a.feature node_modules vendor tmp .git]
        end
        stub(Disk).symlink?('/dir/features/a.feature') { false }
        stub(Disk).directory?('/dir/features/a.feature') { false }
        stub(Disk).readable?('/dir/features/a.feature') { true }
        mock(Disk).read('/dir/features/a.feature') { 'Feature: Clean' }
      end

      it('reads only the feature and returns 0') { expect(run.code).to eq(0) }
    end

    context 'with a feature that is not UTF-8' do
      let(:argv) { ['a.feature'] }
      let(:shown) { "a.feature is not UTF-8, save it as UTF-8\n" }

      before do
        stub(Disk).exist?('/dir/a.feature') { true }
        stub(Disk).file?('/dir/a.feature') { true }
        stub(Disk).readable?('/dir/a.feature') { true }
        stub(Disk).read('/dir/a.feature') { raise Utf16, 'x' }
      end

      it do
        expect { run.code }.to output(shown).to_stderr
      end
      it('returns 2') { expect(run.code).to eq(2) }
    end

    context 'with a folder in the features folder' do
      before do
        stub(Disk).exist?('/dir/features') { true }
        stub(Disk).file?('/dir/features') { false }
        stub(Disk).readable?('/dir/features') { true }
        stub(Disk).executable?('/dir/features') { true }
        stub(Disk).children('/dir/features') { %w[sub] }
        stub(Disk).symlink?('/dir/features/sub') { false }
        stub(Disk).directory?('/dir/features/sub') { true }
        stub(Disk).file?('/dir/features/sub') { false }
        stub(Disk).readable?('/dir/features/sub') { true }
        stub(Disk).executable?('/dir/features/sub') { true }
        stub(Disk).children('/dir/features/sub') { %w[x.feature] }
        stub(Disk).symlink?('/dir/features/sub/x.feature') { false }
        stub(Disk).directory?('/dir/features/sub/x.feature') { false }
        stub(Disk).readable?('/dir/features/sub/x.feature') { true }
        mock(Disk).read('/dir/features/sub/x.feature') { 'Feature: Clean' }
      end

      it('reads the folder') { expect(run.code).to eq(0) }

      let(:expected) { "nothing to check in features/sub/x.feature\n" }

      it 'names the feature with no scenario' do
        expect { run.code }.to output(expected).to_stderr
      end
    end

    context 'with a file that is not a feature in the features folder' do
      before do
        stub(Disk).exist?('/dir/features') { true }
        stub(Disk).file?('/dir/features') { false }
        stub(Disk).readable?('/dir/features') { true }
        stub(Disk).executable?('/dir/features') { true }
        stub(Disk).children('/dir/features') { %w[README.md] }
        stub(Disk).symlink?('/dir/features/README.md') { false }
        stub(Disk).directory?('/dir/features/README.md') { false }
      end

      it('skips the file and returns 0') { expect(run.code).to eq(0) }

      let(:expected) { "nothing to check in features\n" }

      it 'names the features folder with no feature' do
        expect { run.code }.to output(expected).to_stderr
      end
    end

    context 'with a feature that has no scenario' do
      let(:argv) { ['a.feature'] }

      before do
        stub(Disk).exist?('/dir/a.feature') { true }
        stub(Disk).file?('/dir/a.feature') { true }
        stub(Disk).readable?('/dir/a.feature') { true }
        stub(Disk).read('/dir/a.feature') { 'Fearure: Typo' }
      end

      let(:expected) { "nothing to check in a.feature\n" }

      it 'names the feature' do
        expect { run.code }.to output(expected).to_stderr
      end

      it('returns 0') { expect(run.code).to eq(0) }
    end

    context 'with a name that is not UTF-8 beside a feature' do
      let(:lines) do
        "features/bad\uFFFD.md cannot be read, its name is not UTF-8\n" \
          "features/real.feature is not UTF-8, save it as UTF-8\n"
      end

      before do
        stub(Dir).children('/dir/features') { ["bad\xFF.md", 'real.feature'] }
        stub(Disk).exist?('/dir/features') { true }
        stub(Disk).file?('/dir/features') { false }
        stub(Disk).readable?('/dir/features') { true }
        stub(Disk).executable?('/dir/features') { true }
        stub(Disk).symlink?("/dir/features/bad\uFFFD.md") { false }
        stub(Disk).directory?("/dir/features/bad\uFFFD.md") { false }
        stub(Disk).readable?("/dir/features/bad\uFFFD.md") { false }
        stub(Disk).exist?('/dir/features/real.feature') { true }
        stub(Disk).symlink?('/dir/features/real.feature') { false }
        stub(Disk).directory?('/dir/features/real.feature') { false }
        stub(Disk).readable?('/dir/features/real.feature') { true }
        stub(Disk).read('/dir/features/real.feature') { raise Utf16, 'x' }
      end

      it 'names the bad name and the feature' do
        expect { run.code }.to output(lines).to_stderr
      end

      it('returns 2') { expect(run.code).to eq(2) }
    end

    context 'with a dead link given by name' do
      let(:argv) { ['dead.feature'] }
      let(:line) { "dead.feature cannot be read, its link is dead\n" }

      before do
        mock(Disk).absent('dead.feature', '/dir/dead.feature') do
          'dead.feature cannot be read, its link is dead'
        end
      end

      it 'names the link and returns 2' do
        expect { run.code }.to output(line).to_stderr
      end

      it('returns 2') { expect(run.code).to eq(2) }
    end

    context 'with a file in a closed folder given by name' do
      let(:argv) { ['nox/x.feature'] }
      let(:line) { "nox/x.feature cannot be read, check its permissions\n" }

      before do
        mock(Disk).absent('nox/x.feature', '/dir/nox/x.feature') do
          'nox/x.feature cannot be read, check its permissions'
        end
      end

      it 'names the file and returns 2' do
        expect { run.code }.to output(line).to_stderr
      end

      it('returns 2') { expect(run.code).to eq(2) }
    end

    context 'with a folder that cannot be entered' do
      let(:argv) { ['locked'] }
      let(:cannot) { 'locked cannot be read, check its permissions' }

      before do
        stub(Disk).exist?('/dir/locked') { true }
        stub(Disk).file?('/dir/locked') { false }
        stub(Disk).readable?('/dir/locked') { true }
        stub(Disk).executable?('/dir/locked') { false }
        mock(Disk).unread('locked', '/dir/locked') do
          'locked cannot be read, check its permissions'
        end
      end

      it 'names the folder' do
        expect { run.code }.to raise_error(cannot)
      end
    end

    context 'with a folder in the features folder that cannot be entered' do
      let(:folder) { "features/sub cannot be read, check its permissions\n" }

      before do
        stub(Disk).exist?('/dir/features') { true }
        stub(Disk).file?('/dir/features') { false }
        stub(Disk).readable?('/dir/features') { true }
        stub(Disk).executable?('/dir/features') { true }
        stub(Disk).children('/dir/features') { %w[a.feature sub] }
        stub(Disk).symlink?('/dir/features/a.feature') { false }
        stub(Disk).directory?('/dir/features/a.feature') { false }
        stub(Disk).readable?('/dir/features/a.feature') { true }
        mock(Disk).read('/dir/features/a.feature') { 'Feature: Clean' }
        stub(Disk).symlink?('/dir/features/sub') { false }
        stub(Disk).directory?('/dir/features/sub') { true }
        stub(Disk).file?('/dir/features/sub') { false }
        stub(Disk).readable?('/dir/features/sub') { true }
        stub(Disk).executable?('/dir/features/sub') { false }
        mock(Disk).unread('features/sub', '/dir/features/sub') do
          'features/sub cannot be read, check its permissions'
        end
      end

      it 'names the sub folder and returns 2' do
        expect { run.code }.to output(a_string_including(folder)).to_stderr
      end

      it('returns 2') { expect(run.code).to eq(2) }
    end

    context 'with a folder in the features folder with no read right' do
      let(:folder) { "features/nox cannot be read, check its permissions\n" }

      before do
        stub(Disk).exist?('/dir/features') { true }
        stub(Disk).file?('/dir/features') { false }
        stub(Disk).readable?('/dir/features') { true }
        stub(Disk).executable?('/dir/features') { true }
        stub(Disk).children('/dir/features') { %w[nox] }
        stub(Disk).symlink?('/dir/features/nox') { false }
        stub(Disk).directory?('/dir/features/nox') { true }
        stub(Disk).file?('/dir/features/nox') { false }
        stub(Disk).readable?('/dir/features/nox') { false }
        mock(Disk).unread('features/nox', '/dir/features/nox') do
          'features/nox cannot be read, check its permissions'
        end
      end

      it 'names the folder and returns 2' do
        expect { run.code }.to output(folder).to_stderr
      end
    end

    context 'with a call that no shell can run' do
      let(:argv) { ['a.feature'] }
      let(:status) { Object.new }
      let(:text) { "Feature: A\n  Scenario: a\n    * > Agent(x)\n" }
      let(:reason) { 'is not a command, > runs a command' }
      let(:out) { a_string_including("a.feature:3 Agent(...) #{reason}\n") }

      before do
        stub(Disk).exist?('/dir/a.feature') { true }
        stub(Disk).file?('/dir/a.feature') { true }
        stub(Disk).readable?('/dir/a.feature') { true }
        stub(Disk).read('/dir/a.feature') { text }
        stub(status).success? { false }
        words = ['bash', '-n', '-c', 'Agent(x)']
        stub(Output::Command).run(words) { ['', '', status] }
        stub(Legible).new(anything) { stub!.findings { [] } }
      end

      it 'names the call with its line' do
        expect { run.code }.to output(out).to_stdout
      end

      it('returns 1') { expect(run.code).to eq(1) }
    end

    context 'with no bash' do
      let(:argv) { ['a.feature'] }
      let(:text) { "Feature: A\n  Scenario: a\n    * > Agent(x)\n" }
      let(:missing) { ['', '', Output::Command::Missing.new('bash')] }

      before do
        stub(Disk).exist?('/dir/a.feature') { true }
        stub(Disk).file?('/dir/a.feature') { true }
        stub(Disk).readable?('/dir/a.feature') { true }
        stub(Disk).read('/dir/a.feature') { text }
        stub(Output::Command).run(['bash', '-n', '-c', 'Agent(x)']) { missing }
        stub(Legible).new(anything) { stub!.findings { [] } }
      end

      it 'says bash is not installed' do
        expect { run.code }.to output("bash is not installed\n").to_stderr
      end

      it('returns 1') { expect(run.code).to eq(1) }
    end

    context 'with a new step in the features folder' do
      let(:step) { Finding.new(3, nil, '^x is new', 'features/s.rb') }
      let(:line) { "features/s.rb:3 ^x is new\n" }
      let(:steps_found) { [step] }

      before do
        stub(Disk).exist?('/dir/features') { true }
        stub(Features).new('/dir') { stub!.files('features') { [] } }
      end

      it 'names the new step' do
        expect { run.code }.to output(line).to_stdout
      end

      it('returns 1') { expect(run.code).to eq(1) }
    end

    context 'with a ruby step file that is not UTF-8' do
      let(:steps_wide) { ['features/s.rb'] }
      let(:shown) do
        "nothing to check in features\n" + "features/s.rb #{Disk.wide}\n"
      end

      before do
        stub(Disk).exist?('/dir/features') { true }
        stub(Features).new('/dir') { stub!.files('features') { [] } }
      end

      it 'names the file' do
        expect { run.code }.to output(shown).to_stderr
      end

      it('returns 2') { expect(run.code).to eq(2) }
    end

    context 'with a ruby step file that cannot be read' do
      let(:steps_unread) { ['features/s.rb'] }
      let(:shown) do
        "nothing to check in features\n" + "#{unread}\n"
      end
      let(:unread) { Disk.unread('features/s.rb', '/dir/features/s.rb') }

      before do
        stub(Disk).exist?('/dir/features') { true }
        stub(Features).new('/dir') { stub!.files('features') { [] } }
      end

      it 'names the file' do
        expect { run.code }.to output(shown).to_stderr
      end

      it('returns 2') { expect(run.code).to eq(2) }
    end

    context 'with an unreadable file that cukes also lists' do
      let(:steps_unread) { ['features/s.rb'] }
      let(:unread) { Disk.unread('features/s.rb', '/dir/features/s.rb') }
      let(:once) { "#{unread}\n" }
      let(:listed) { ['features/s.rb'] }

      before do
        stub(Disk).exist?('/dir/features') { true }
        stub(Features).new('/dir') { stub!.files('features') { listed } }
      end

      it('names it once') { expect { run.code }.to output(once).to_stderr }

      it('returns 2') { expect(run.code).to eq(2) }
    end

    context 'with finds of both checks out of line order' do
      let(:argv) { ['a.feature'] }
      let(:out) do
        "a.feature:2 runs\na.feature:3 legible\n" \
          "a.feature:3 runs\na.feature:5 legible\n"
      end

      def find(line, text)
        Output::Finding.new(line, nil, text)
      end

      before do
        stub(Disk).exist?('/dir/a.feature') { true }
        stub(Disk).file?('/dir/a.feature') { true }
        stub(Disk).readable?('/dir/a.feature') { true }
        stub(Disk).read('/dir/a.feature') { 'Feature: Clean' }
        stub(Legible).new([]) do
          stub!.findings { [find(5, 'legible'), find(3, 'legible')] }
        end
        stub(Cukes::Shell).new(anything) do
          stub!.findings { [find(2, 'runs'), find(3, 'runs')] }
        end
      end

      it 'shows the finds by line, the checks in order on one line' do
        expect { run.code }.to output(out).to_stdout
      end
    end
  end
end
