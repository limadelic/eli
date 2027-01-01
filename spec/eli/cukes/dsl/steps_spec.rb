module Eli
  module Cukes
    module Dsl
      RSpec.describe Steps do
        Disk = Config::Disk
        Utf16 = Config::Utf16

        let(:list) { described_class.new('/dir', 'features') }

        subject(:found) do
          list.findings.map { |f| [f.file, f.line, f.text] }
        end

        let(:file) { 'features/support/steps.rb' }
        let(:tail) { 'is a new step, only the human adds one with eli dsl' }
        let(:command) { "When(/^> (.+)$/) do |line, *doc|\nend\n" }
        let(:top) { %w[support] }
        let(:dsl) { nil }
        let(:text) { command + "Then(/^the output is (.+)$/) do\nend\n" }

        before do
          stub(Disk).directory?('/dir/features') { true }
          stub(Disk).children('/dir/features') { top }
          stub(Disk).directory?('/dir/features/support') { true }
          stub(Disk).children('/dir/features/support') { %w[steps.rb] }
          stub(Disk).read('/dir/features/support/steps.rb') { text }
          stub(Disk).file?('/dir/features/dsl.txt') { !dsl.nil? }
          stub(Disk).read('/dir/features/dsl.txt') { dsl }
        end

        it 'names a regex step that no cuke has' do
          expect(found).to eq([[file, 3, "^the output is (.+)$ #{tail}"]])
        end

        context 'with a string step' do
          let(:text) { command + "Given 'the output is' do\nend\n" }

          it 'names the string' do
            expect(found).to eq([[file, 3, "the output is #{tail}"]])
          end
        end

        context 'with a %r step' do
          let(:text) { command + "Then %r{^the output is} do\nend\n" }

          it 'names the pattern' do
            expect(found).to eq([[file, 3, "^the output is #{tail}"]])
          end
        end

        context 'with no command step' do
          let(:text) { "Given(/^x$/) do\nend\n" }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with a pattern in dsl.txt' do
          let(:dsl) { "\n^the output is (.+)$\n\n" }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with a line that only starts with a step word' do
          let(:text) { command + "steps = 'the output is'\n" }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with a ruby file that is not UTF-8' do
          before do
            stub(Disk).read('/dir/features/support/steps.rb') do
              raise Utf16, 'x'
            end
          end

          it('names nothing') { expect(found).to eq([]) }

          it('names the file as not UTF-8') { expect(list.wide).to eq([file]) }
        end

        context 'with a file that is not ruby beside the steps' do
          let(:top) { %w[support README.md] }

          before do
            stub(Disk).directory?('/dir/features/README.md') { false }
          end

          it 'names only the step' do
            expect(found).to eq([[file, 3, "^the output is (.+)$ #{tail}"]])
          end
        end
      end
    end
  end
end
