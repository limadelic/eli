module Eli
  module Cukes
    module Dsl
      RSpec.describe Steps do
        Disk = Config::Disk
        Utf16 = Config::Utf16

        let(:tail) { 'is a new step, type: eli dsl' }
        let(:path) { 'features' }
        let(:list) { described_class.new('/dir', path) }
        let(:file) { 'features/support/steps.rb' }
        let(:command) { "When(/^> (.+)$/) do\nend\n" }
        let(:cuke) { "Feature: x\n  Scenario: y\n    * > eli\n" }
        let(:dsl) { '' }
        let(:text) { command + "When(/^the output is (.+)$/) do\nend\n" }
        let(:support) { %w[steps.rb] }
        let(:cli) { %w[x.feature] }
        let(:hits) { [new_step('^the output is (.+)$')] }
        let(:broken) { 'features/support/broken.rb' }
        let(:folder) { 'features/support' }
        let(:dsl_path) { 'features/dsl.txt' }

        subject(:found) do
          list.findings.map { |f| [f.file, f.line, f.text] }
        end

        before do
          stub(Disk).directory?('/dir/features') { true }
          stub(Disk).symlink?('/dir/features') { false }
          stub(Disk).children('/dir/features') { %w[support start dsl.txt] }
          stub(Disk).directory?('/dir/features/support') { true }
          stub(Disk).symlink?('/dir/features/support') { false }
          stub(Disk).children('/dir/features/support') { support }
          stub(Disk).directory?('/dir/features/start') { true }
          stub(Disk).symlink?('/dir/features/start') { false }
          stub(Disk).children('/dir/features/start') { cli }
          code('/dir/features/support/steps.rb') { text }
          code('/dir/features/start/x.feature') { cuke }
          stub(Disk).file?('/dir/features/dsl.txt') { true }
          code('/dir/features/dsl.txt') { dsl }
        end

        def gone = SystemCallError.new('gone', 2)
        def denied = SystemCallError.new('denied', 13)

        def code(path, &body)
          stub(Disk).directory?(path) { false }
          stub(Disk).read(path, &body)
        end

        def new_step(pattern, line = 3)
          [file, line, "#{pattern} #{tail}"]
        end

        def red(pattern, line = 3)
          [file, line, "#{pattern} is not plain text, write the pattern out"]
        end

        context 'with a regex step that no cuke has' do
          it('names the pattern') { expect(found).to eq(hits) }
        end

        context 'with two steps on a line' do
          let(:text) { command + "When(/a/) {}; When(/b/) {}\n" }
          let(:hits) { [new_step('a'), new_step('b')] }

          it('names both') { expect(found).to eq(hits) }
        end

        context 'with the pattern on the next line' do
          let(:text) { command + "When(\n  /x/\n) do\nend\n" }
          let(:hits) { [new_step('x')] }

          it('names the pattern') { expect(found).to eq(hits) }
        end

        context 'with a %r flag' do
          let(:text) { command + "When(%r[x]i) do\nend\n" }
          let(:hits) { [new_step('/x/i')] }

          it('names the source with its flag') { expect(found).to eq(hits) }
        end

        context 'with an escaped slash' do
          let(:text) { command + "When(/^a\\/b$/) do\nend\n" }
          let(:hits) { [new_step('^a\\/b$')] }

          it('names the escape') { expect(found).to eq(hits) }
        end

        context 'with braces in a regex' do
          let(:text) { command + "When(%r{a{2}}) do\nend\n" }
          let(:hits) { [new_step('a{2}')] }

          it('names the pattern') { expect(found).to eq(hits) }
        end

        context 'with quotes in a string' do
          let(:text) { command + %q(Given "the \"q\" is" do) + "\nend\n" }
          let(:hits) { [new_step('"the \\"q\\" is"')] }

          it('names the string') { expect(found).to eq(hits) }
        end

        context 'with a string step' do
          let(:text) { command + "Given 'the output is' do\nend\n" }
          let(:hits) { [new_step('"the output is"')] }

          it('names the string in quotes') { expect(found).to eq(hits) }
        end

        context 'with a flag in dsl.txt for the same regex text' do
          let(:text) { command + "When(/x/i) do\nend\n" }
          let(:dsl) { "x\n" }
          let(:hits) { [new_step('/x/i')] }

          it('names it again') { expect(found).to eq(hits) }
        end

        context 'with a string and a regex of one text' do
          let(:text) { command + "When('x') do\nend\n" }
          let(:dsl) { "x\n" }
          let(:hits) { [new_step('"x"')] }

          it('names the string again') { expect(found).to eq(hits) }
        end

        context 'with a string in dsl.txt' do
          let(:text) { command + "When(\"x\") do\nend\n" }
          let(:dsl) { "\"x\"\n" }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with a regex of a quoted text and a string in dsl.txt' do
          let(:text) { command + "When(/\"x\"/) do\nend\n" }
          let(:dsl) { "\"x\"\n" }
          let(:hits) { [new_step('/"x"/')] }

          it('names it again') { expect(found).to eq(hits) }
        end

        context 'with a regex of a flagged regex and its key in dsl.txt' do
          let(:text) { command + "When(%r{/x/i}) do\nend\n" }
          let(:dsl) { "/x/i\n" }
          let(:hits) { [new_step('//x/i/')] }

          it('names it again') { expect(found).to eq(hits) }
        end

        context 'with a pattern that is not plain text in dsl.txt' do
          let(:text) { command + "When(X) {}\n" }
          let(:dsl) { "X\n" }
          let(:hits) { [red('X')] }

          it('names it red anyway') { expect(found).to eq(hits) }
        end

        context 'with a step without parens' do
          let(:text) { command + "Given /x/ do\nend\n" }
          let(:hits) { [new_step('x')] }

          it('names the pattern') { expect(found).to eq(hits) }
        end

        context 'with a step in a block' do
          let(:text) { command + "[1].each { When(/x/) {} }\n" }
          let(:hits) { [new_step('x')] }

          it('names the pattern') { expect(found).to eq(hits) }
        end

        context 'with a block argument' do
          let(:text) { command + "When(/x/, &thing)\n" }
          let(:hits) { [new_step('x')] }

          it('names the pattern') { expect(found).to eq(hits) }
        end

        context 'with a constant' do
          let(:text) { command + "When(X) {}\n" }
          let(:hits) { [red('X')] }

          it('names it red') { expect(found).to eq(hits) }
        end

        context 'with Regexp.new' do
          let(:text) { command + %q(When(Regexp.new("y")) {}) + "\n" }
          let(:hits) { [red('Regexp.new("y")')] }

          it('names it red') { expect(found).to eq(hits) }
        end

        context 'with a multi line argument' do
          let(:text) { command + "When(Regexp.new(\n  \"y\"\n)) {}\n" }
          let(:hits) { [red('Regexp.new(   "y" )')] }

          it('names it red on one line') { expect(found).to eq(hits) }
        end

        context 'with an interpolated regex' do
          let(:text) { command + "When(/a\#{b}/) do\nend\n" }
          let(:hits) { [red('/a#{b}/')] }

          it('names it red') { expect(found).to eq(hits) }
        end

        context 'with a heredoc' do
          let(:text) { command + "S = <<~TXT\nWhen(/x/) do\nTXT\n" }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with a comment' do
          let(:text) { command + "# When(/x/) do\n" }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with a lowercase step' do
          let(:text) { command + "step 'x' do\nend\n" }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with a step bound to a method' do
          let(:text) { command + "Given(/^the output is (.+)$/, :name_it)\n" }

          it('names the pattern') { expect(found).to eq(hits) }
        end

        context 'with a step bound to a method on a receiver' do
          let(:text) do
            command + "Given(/^the output is (.+)$/, :name_it, on: -> { x })\n"
          end

          it('names the pattern') { expect(found).to eq(hits) }
        end

        context 'with a pattern and no block or method' do
          let(:text) { command + "Given(/^the output is (.+)$/)\n" }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with no block' do
          let(:text) { command + "Then(/x/)\n" }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with the command only' do
          let(:text) { command }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with a pattern in dsl.txt' do
          let(:dsl) { "\n^the output is (.+)$\n\n" }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with no cuke that has a command line' do
          let(:cuke) { "Feature: x\n  * eli\n" }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with two spaces after the star in the cuke' do
          let(:cuke) { "Feature: x\n  Scenario: y\n    *  > eli\n" }

          it('names the step') { expect(found).to eq(hits) }
        end

        context 'with self as the receiver' do
          let(:text) { command + "self.When(/^the output is (.+)$/) do\nend\n" }

          it('names the step') { expect(found).to eq(hits) }
        end

        context 'with a pattern over two lines' do
          let(:text) { command + "When(/^the output\n  is (.+)$/) do\nend\n" }
          let(:hits) { [new_step('^the output   is (.+)$')] }

          it('names it on one line') { expect(found).to eq(hits) }
        end

        context 'with a dsl line that is a prefix of the pattern' do
          let(:dsl) { "^the output\n" }

          it('names the step') { expect(found).to eq(hits) }
        end

        context 'with a dsl line that has a space after the pattern' do
          let(:dsl) { "^the output is (.+)$ \n" }

          it('names the step') { expect(found).to eq(hits) }
        end

        context 'with a dsl line in CRLF' do
          let(:dsl) { "^the output is (.+)$\r\n" }

          it('knows the step') { expect(found).to eq([]) }
        end

        context 'with a changed command' do
          let(:text) { command + "When(/^> (.*)$/) do\nend\n" }
          let(:hits) { [new_step('^> (.*)$')] }

          it('names the changed command') { expect(found).to eq(hits) }
        end

        context 'with a path inside the features folder' do
          let(:path) { 'features/start' }

          it('reads the features folder') { expect(found).to eq(hits) }
        end

        context 'with a folder named like a ruby file' do
          let(:support) { %w[x.rb steps.rb] }

          before do
            stub(Disk).directory?('/dir/features/support/x.rb') { true }
            stub(Disk).symlink?('/dir/features/support/x.rb') { false }
            stub(Disk).children('/dir/features/support/x.rb') { [] }
          end

          it('names only the step') { expect(found).to eq(hits) }
        end

        context 'with a linked folder' do
          let(:support) { %w[up steps.rb] }

          before do
            stub(Disk).symlink?('/dir/features/support/up') { true }
            stub(Disk).directory?('/dir/features/support/up') { true }
          end

          it('does not walk it') { expect(found).to eq(hits) }
        end

        context 'with a linked file' do
          before do
            stub(Disk).symlink?('/dir/features/support/steps.rb') { true }
          end

          it('reads it as a file') { expect(found).to eq(hits) }
        end

        context 'with a dead link' do
          let(:support) { %w[broken.rb] }

          before do
            code('/dir/features/support/broken.rb') { raise gone }
          end

          it('names it as unread') { expect(list.unread).to eq([broken]) }
        end

        context 'with a folder that cannot be listed' do
          let(:support) { raise denied }

          it('names the folder') { expect(list.unread).to eq([folder]) }
        end

        context 'with a cuke folder that cannot be listed' do
          let(:cli) { raise denied }

          it('names it for the run to skip') do
            expect(list.unread).to eq(['features/start'])
          end
        end

        context 'with a ruby file that is not UTF-8' do
          let(:text) { raise Utf16, 'x' }

          it('names the file as not UTF-8') { expect(list.wide).to eq([file]) }
        end

        context 'with a dsl.txt that is not UTF-8' do
          let(:dsl) { raise Utf16, 'x' }

          it('names dsl.txt') { expect(list.wide).to eq([dsl_path]) }

          let(:reply) { 'features/dsl.txt is not UTF-8, save it as UTF-8' }

          it('names the problem') { expect(list.dsl_problem).to eq(reply) }
        end

        context 'with a dsl.txt that cannot be read' do
          let(:dsl) { raise denied }

          let(:reply) { 'x cannot be read' }

          before { stub(Disk).unread { reply } }

          it('names dsl.txt') { expect(list.unread).to eq([dsl_path]) }

          it('names the problem') { expect(list.dsl_problem).to eq(reply) }
        end

        context 'with a dsl.txt that is readable' do
          it('names no problem') { expect(list.dsl_problem).to be_nil }
        end

        context 'with a cuke that cannot be read' do
          let(:cuke) { raise denied }

          it('names nothing') { expect(found).to eq([]) }
        end

        context 'with no dsl.txt' do
          let(:dsl) { "^the output is (.+)$\n" }

          before { stub(Disk).file?('/dir/features/dsl.txt') { false } }

          it('reads no dsl.txt') { expect(found).to eq(hits) }
        end

        context 'with the features folder that cannot be listed' do
          let(:reply) { 'features cannot be read' }

          before do
            stub(Disk).children('/dir/features') { raise denied }
            stub(Disk).unread { reply }
          end

          it('names the folder') { expect(list.dsl_problem).to eq(reply) }
        end

        context 'with a path with no features folder' do
          it 'keeps the path as the folder' do
            expect(described_class.new('/dir', 'tools').folder).to eq('tools')
          end
        end
      end
    end
  end
end
