module Eli
  module Langs
    RSpec.describe Tongue do
      let(:perl) { 'perl' }
      let(:py) { 'python3' }
      let(:py2) { 'python2.7' }
      let(:kind) { 'python' }

      def of(line) = described_class.of_line(line)

      it 'names a perl flag' do
        expect(of("#{perl} -e 1")).to eq('perl')
      end

      it 'names a perl module flag' do
        expect(of("#{perl} -MTime::HiRes -e 1")).to eq('perl')
      end

      it 'names a python flag' do
        expect(of("#{py} -c 'print(1)'")).to eq('python')
      end

      it 'names a python module' do
        expect(of("#{py} -m x")).to eq('python')
      end

      it 'names a python version' do
        expect(of("#{py2} -c 1")).to eq('python')
      end

      it 'names a python script' do
        expect(of("#{py} tools/x.py")).to eq('python')
      end

      it 'names a perl script' do
        expect(of("#{perl} x.pl")).to eq('perl')
      end

      it 'names a heredoc' do
        expect(of("#{py} <<EOF")).to eq('python')
      end

      it 'names a heredoc with a dash' do
        expect(of("#{py} - <<EOF")).to eq('python')
      end

      it 'names a list flag' do
        expect(of("'#{perl}', '-e'")).to eq('perl')
      end

      it 'names a list script' do
        expect(of(%("#{py}", "x.py"))).to eq('python')
      end

      it 'names a shebang' do
        expect(of("#!/usr/bin/env #{py}")).to eq(kind)
      end

      it 'names a shebang with env and an option' do
        expect(of("#!/usr/bin/env -S #{py} -u")).to eq(kind)
      end

      it 'leaves a shebang of another command that names a word in prose' do
        expect(of("#!/bin/sh # #{perl} is the old way")).to be_nil
      end

      it 'names a path' do
        expect(of("/usr/bin/#{py}")).to eq('python')
      end

      it 'leaves a name in prose' do
        expect(of("never write #{perl}")).to be_nil
      end

      it 'leaves a list of words' do
        expect(of("%w[sed #{perl} awk]")).to be_nil
      end

      it 'leaves a permission' do
        expect(of("Bash(#{py}:*)")).to be_nil
      end

      it 'leaves a longer word' do
        expect(of("#{py}ic -e")).to be_nil
      end

      it 'leaves a line with no word' do
        expect(of('puts 1')).to be_nil
      end

      it 'leaves a rule that names python' do
        expect(of('- No rm, mv to /tmp. No python, use node or ruby')).to be_nil
      end

      context 'when a prose line names python' do
        let(:line) do
          '❯ bro i should really post this in that thing is the best since ' \
            'monty python guard guard the'
        end

        it('leaves it') { expect(of(line)).to be_nil }
      end

      context 'when a rule names the test suite' do
        let(:line) do
          '- The whole test suite runs only in CI. ' \
            'At work, run only the tests of what you change.'
        end

        it('leaves it') { expect(of(line)).to be_nil }
      end

      it 'leaves a quoted tool name' do
        expect(of('"ExitPlanMode",')).to be_nil
      end

      it 'names a perl file' do
        expect(described_class.of_file('run.pl')).to eq('perl')
      end

      it 'names a python file' do
        expect(described_class.of_file('run.py')).to eq('python')
      end

      it 'leaves a markdown file' do
        expect(described_class.of_file('a.md')).to be_nil
      end
    end
  end
end
