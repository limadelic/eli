module Eli
  module Cukes
    RSpec.describe Run do
      Disk = Config::Disk
      Steps = Dsl::Steps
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
          stub(Output::Command).run(['bash', '-n', '-c', 'Agent(x)']) do
            missing
          end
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
          stub(Shell).new(anything) do
            stub!.findings { [find(2, 'runs'), find(3, 'runs')] }
          end
        end

        it 'shows the finds by line, the checks in order on one line' do
          expect { run.code }.to output(out).to_stdout
        end
      end
    end
  end
end
