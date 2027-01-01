module Eli
  module Cukes
    module Dsl
      RSpec.describe Run do
        Disk = Config::Disk
        Terminal = Output::Terminal
        Finding = Output::Finding

        subject(:run) { described_class.new(argv, '/dir') }

        let(:argv) { [] }
        let(:hit) { Steps::Definition.new('features/s.rb', 3, '^x (.+)$') }
        let(:cukes) { [] }

        def steps_double(news)
          Object.new.tap do |object|
            stub(object).news { news }
            stub(object).dsl_file { '/dir/features/dsl.txt' }
          end
        end

        before do
          stub(Terminal).tty? { true }
        end

        context 'with no terminal' do
          before do
            stub(Terminal).tty? { false }
            dont_allow(Steps).new
          end

          it 'refuses on stderr' do
            expect { run.code }
              .to output("eli dsl: only the human adds a step, in a terminal\n")
              .to_stderr
          end

          it('returns 1') { expect(run.code).to eq(1) }
        end

        context 'with two paths' do
          let(:argv) { %w[a b] }

          before { dont_allow(Steps).new }

          it 'names the usage on stderr' do
            expect { run.code }.to output("usage: eli dsl [PATH]\n").to_stderr
          end

          it('returns 1') { expect(run.code).to eq(1) }
        end

        context 'with no new step' do
          before do
            stub(Steps).new('/dir', 'features') { steps_double([]) }
          end

          it 'says no new step' do
            expect { run.code }.to output("no new step\n").to_stdout
          end

          it('returns 0') { expect(run.code).to eq(0) }
        end

        context 'with a new step' do
          let(:answer) { "y\n" }
          let(:shown) do
            "^x (.+)$ is a new step, 1 lines\n" \
              "features/a.feature:7 x 1\n"
          end

          before do
            stub(Steps).new('/dir', 'features') { steps_double([hit]) }
            stub(Uses).new('/dir', 'features') do
              stub!.of('^x (.+)$') { cukes }
            end
            stub(Terminal).ask('add it? y/n: ') { answer }
          end

          let(:cukes) { [Finding.new(7, nil, 'x 1', 'features/a.feature')] }

          context 'when the human says y' do
            it 'adds the pattern to dsl.txt' do
              mock(Disk).append('/dir/features/dsl.txt', "^x (.+)$\n")
              run.code
            end

            it 'says the pattern is in the DSL' do
              mock(Disk).append('/dir/features/dsl.txt', "^x (.+)$\n")
              expect { run.code }
                .to output("#{shown}^x (.+)$ is in the DSL\n").to_stdout
            end

            it('returns 0') do
              mock(Disk).append('/dir/features/dsl.txt', "^x (.+)$\n")
              expect(run.code).to eq(0)
            end
          end

          {
            'n' => "n\n",
            'an empty answer' => '',
            'the end of input' => nil
          }.each do |name, reply|
            context "when the answer is #{name}" do
              let(:answer) { reply }

              it 'leaves dsl.txt as it is' do
                dont_allow(Disk).append
                run.code
              end

              it 'says the step and nothing more' do
                dont_allow(Disk).append
                expect { run.code }.to output(shown).to_stdout
              end

              it('returns 0') do
                dont_allow(Disk).append
                expect(run.code).to eq(0)
              end
            end
          end

          context 'when no cuke uses the step' do
            let(:cukes) { [] }
            let(:answer) { "y\n" }
            let(:none) do
              "^x (.+)$ is a new step, 0 lines\nno cuke uses it\n" \
                "^x (.+)$ is in the DSL\n"
            end

            it 'says no cuke uses it' do
              mock(Disk).append('/dir/features/dsl.txt', "^x (.+)$\n")
              expect { run.code }
                .to output(none).to_stdout
            end
          end
        end
      end
    end
  end
end
