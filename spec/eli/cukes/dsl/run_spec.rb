module Eli
  module Cukes
    module Dsl
      RSpec.describe Run do
        Disk = Config::Disk
        Terminal = Output::Terminal
        Finding = Output::Finding
        Definition = Scan::Definition
        Name = '^x (.+)$'
        Refusal = "eli dsl: only the human adds a step, in a terminal\n"
        Usage = "usage: eli dsl [PATH]\n"
        Added = "#{Name} is in the DSL\n"
        Pattern = "#{Name}\n"

        subject(:run) { described_class.new(argv, '/dir') }

        let(:argv) { [] }
        let(:red) { 'X is not plain text, write the pattern out' }
        let(:hit) { Definition.new('features/s.rb', 3, Name) }
        let(:cukes) { [] }
        let(:answer) { "y\n" }
        let(:head) { "#{Name} is a new step" }
        let(:shown) { "#{head}, used in 1 line\nfeatures/a.feature:7 x 1\n" }
        let(:none) { "#{head}\nno cuke uses it\n#{Added}" }
        let(:four) do
          (1..4).map { |n| Finding.new(n, nil, "x #{n}", 'features/a.feature') }
        end
        let(:three) { four.first(3).map { |cuke| "#{cuke}\n" }.join }

        def steps_double(news, problem: nil, bad: [])
          Object.new.tap do |object|
            stub(object).news { news }
            stub(object).dsl_problem { problem }
            dsl_stubs(object, bad)
          end
        end

        def dsl_stubs(object, bad)
          stub(object).folder { 'features' }
          stub(object).dsl_path { 'features/dsl.txt' }
          stub(object).dsl_file { '/dir/features/dsl.txt' }
          stub(object).red_findings { bad }
        end

        def said(text) = expect { run.code }.to output(text).to_stdout

        def errs(text) = expect { run.code }.to output(text).to_stderr

        before do
          stub(Terminal).tty? { true }
          stub(Disk).exist?('/dir/features') { true }
        end

        context 'with no terminal' do
          before do
            stub(Terminal).tty? { false }
            dont_allow(Steps).new
          end

          it('refuses on stderr') { errs(Refusal) }

          it('returns 1') { expect(run.code).to eq(1) }
        end

        context 'with two paths' do
          let(:argv) { %w[a b] }

          before { dont_allow(Steps).new }

          it('names the usage on stderr') { errs(Usage) }

          it('returns 1') { expect(run.code).to eq(1) }
        end

        context 'with a path that is missing' do
          let(:argv) { %w[nope] }

          before do
            stub(Disk).exist?('/dir/nope') { false }
            dont_allow(Steps).new
          end

          it('names it as the cukes command does') do
            errs("no file nope, check the path\n")
          end

          it('returns 2') { expect(run.code).to eq(2) }
        end

        context 'with a path inside the features folder' do
          let(:argv) { ['features/start'] }
          let(:cukes) { [Finding.new(7, nil, 'x 1', 'features/a.feature')] }

          before do
            stub(Disk).exist?('/dir/features/start') { true }
            stub(Steps).new('/dir', 'features/start') { steps_double([hit]) }
            stub(Uses).new('/dir', 'features') { stub!.of(Name) { cukes } }
            stub(Terminal).ask('add it? y/n: ') { 'n' }
          end

          it('counts the cuke lines of the whole features folder') do
            said("#{head}, used in 1 line\nfeatures/a.feature:7 x 1\n")
          end
        end

        context 'with no new step' do
          before { stub(Steps).new('/dir', 'features') { steps_double([]) } }

          it('says no new step') { said("no new step\n") }

          it('returns 0') { expect(run.code).to eq(0) }
        end

        context 'with a pattern that is not plain text' do
          let(:bad) do
            Finding.new(3, nil, red, 's.rb')
          end

          before do
            stub(Steps).new('/dir', 'features') do
              steps_double([], bad: [bad])
            end
            dont_allow(Terminal).ask
          end

          it('names the line on stdout') do
            said("s.rb:3 X is not plain text, write the pattern out\n")
          end

          it('returns 1') { expect(run.code).to eq(1) }
        end

        context 'with a new step and a pattern that is not plain text' do
          let(:bad) do
            Finding.new(3, nil, red, 's.rb')
          end
          let(:cukes) { [Finding.new(7, nil, 'x 1', 'features/a.feature')] }

          before do
            stub(Steps).new('/dir', 'features') do
              steps_double([hit], bad: [bad])
            end
            stub(Uses).new('/dir', 'features') { stub!.of(Name) { cukes } }
            stub(Terminal).ask('add it? y/n: ') { 'n' }
          end

          it('names the line, then asks the new step') do
            said("s.rb:3 X is not plain text, write the pattern out\n#{shown}")
          end

          it('returns 1') { expect(run.code).to eq(1) }
        end

        context 'with a dsl.txt that cannot be read' do
          before do
            problem = 'features/dsl.txt cannot be read, check its permissions'
            stub(Steps).new('/dir', 'features') do
              steps_double([hit], problem: problem)
            end
            dont_allow(Terminal).ask
          end

          it('names the problem on stderr') do
            errs("features/dsl.txt cannot be read, check its permissions\n")
          end

          it('says no step') do
            expect { run.code }.not_to output(/new step/).to_stdout
          end

          it('returns 2') { expect(run.code).to eq(2) }
        end

        context 'with a new step' do
          before do
            stub(Steps).new('/dir', 'features') { steps_double([hit]) }
            stub(Uses).new('/dir', 'features') { stub!.of(Name) { cukes } }
            stub(Terminal).ask('add it? y/n: ') { answer }
          end

          let(:cukes) { [Finding.new(7, nil, 'x 1', 'features/a.feature')] }

          context 'when the human says y' do
            before { mock(Disk).append('/dir/features/dsl.txt', Pattern) }

            it('adds the pattern to dsl.txt') { run.code }

            it('says the pattern is in the DSL') { said(shown + Added) }

            it('returns 0') { expect(run.code).to eq(0) }
          end

          context 'when dsl.txt cannot be written' do
            before do
              stub(Disk).append do
                raise SystemCallError.new('denied', 13)
              end
            end

            let(:failure) do
              "features/dsl.txt cannot be written, check its permissions\n"
            end

            it('names dsl.txt on stderr') { errs(failure) }

            it('says no step is in the DSL') do
              expect { run.code }.not_to output(/in the DSL/).to_stdout
            end

            it('returns 2') { expect(run.code).to eq(2) }
          end

          {
            'n' => "n\n",
            'an empty answer' => '',
            'the end of input' => nil
          }.each do |name, reply|
            context "when the answer is #{name}" do
              let(:answer) { reply }

              before { dont_allow(Disk).append }

              it('leaves dsl.txt as it is') { run.code }

              it('says the step and nothing more') { said(shown) }

              it('returns 0') { expect(run.code).to eq(0) }
            end
          end

          ['yes', 'Y', ' y'].each do |text|
            context "when the answer is #{text.inspect}" do
              let(:answer) { "#{text}\n" }

              before { dont_allow(Disk).append }

              it('leaves dsl.txt as it is') { run.code }

              it('returns 0') { expect(run.code).to eq(0) }
            end
          end

          context 'when no cuke uses the step' do
            let(:cukes) { [] }

            before { mock(Disk).append('/dir/features/dsl.txt', Pattern) }

            it('says no cuke uses it') { said(none) }
          end

          context 'with four cuke lines' do
            let(:cukes) { four }
            let(:answer) { "n\n" }

            before { dont_allow(Disk).append }

            it('shows three lines and the count') do
              said("#{head}, used in 4 lines\n#{three}")
            end
          end
        end

        context 'with two new steps' do
          let(:other) { Definition.new('features/t.rb', 4, '^y$') }
          let(:second) { '^y$ is a new step' }

          before do
            stub(Steps).new('/dir', 'features') { steps_double([hit, other]) }
            stub(Uses).new('/dir', 'features') do
              Object.new.tap do |uses|
                stub(uses).of(Name) { [] }
                stub(uses).of('^y$') { [] }
              end
            end
            stub(Terminal).ask('add it? y/n: ') { "n\n" }
          end

          it('puts one empty line between the steps') do
            said("#{head}\nno cuke uses it\n\n#{second}\nno cuke uses it\n")
          end
        end
      end
    end
  end
end
