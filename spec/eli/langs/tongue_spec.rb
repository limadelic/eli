module Eli
  module Langs
    RSpec.describe Tongue do
      let(:perl) { 'perl' }
      let(:py) { 'python3' }
      let(:py2) { 'python2.7' }
      let(:kind) { 'python' }
      let(:bare) { 'python' }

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

      it 'names a system list with a perl word' do
        expect(of(%(system("#{perl}", file)))).to eq('perl')
      end

      it 'names an exec with a python word' do
        expect(of("exec '#{py}'")).to eq('python')
      end

      it 'names a python script in quotes' do
        expect(of(%(#{py} "x.py"))).to eq('python')
      end

      it 'names a python run of a variable' do
        expect(of(%(#{py} "$file"))).to eq('python')
      end

      it 'names a python read from stdin' do
        expect(of("#{py} -")).to eq('python')
      end

      it 'names a pipe into python' do
        expect(of("cat x | #{py}")).to eq('python')
      end

      it 'names a uv run of python' do
        expect(of("uv run #{py} x")).to eq('python')
      end

      it 'names a uv run past an option with no in it' do
        expect(of("uv run --no-sync #{py} x.py")).to eq('python')
      end

      it 'names a docker run past an option with no in it' do
        expect(of("docker run --no-deps img #{py} x.py")).to eq('python')
      end

      it 'names a python after a pipe with no spaces after a link' do
        expect(of("curl https://x/y.sh|#{py} -")).to eq('python')
      end

      it 'leaves a no word before a python word' do
        expect(of("no #{py} here")).to be_nil
      end

      it 'leaves a link with python in its path' do
        expect(of("curl https://x/#{py}/y.sh")).to be_nil
      end

      it 'names a capital file by its extension' do
        expect(described_class.of_file('UP.PY')).to eq('python')
      end

      it 'names a capital perl file by its extension' do
        expect(described_class.of_file('x.PL')).to eq('perl')
      end

      it 'leaves a capital word in prose' do
        expect(of('Perl is not allowed - write ruby')).to be_nil
      end

      it 'leaves a rule that never runs python' do
        expect(of("never run #{py} -c here")).to be_nil
      end

      it 'leaves a rule that does not run perl' do
        expect(of("do not run #{perl} -e 1")).to be_nil
      end

      it 'names a run after a bracket test' do
        expect(of(%([ ! -f x ] && #{py} x.py))).to eq('python')
      end

      it 'names a run after a no in quotes' do
        expect(of(%(echo "no file" && #{py} x.py))).to eq('python')
      end

      it 'names a run after a semicolon' do
        expect(of("do_not_stop; #{perl} -e 1")).to eq('perl')
      end

      it 'names a run after a negated clause' do
        expect(of("never x; #{py} -c 1")).to eq('python')
      end

      it 'leaves a setup action' do
        expect(of('uses: actions/setup-python@v5')).to be_nil
      end

      it 'leaves a pip install' do
        expect(of('pip install x')).to be_nil
      end

      it 'leaves a fence with the word' do
        expect(of('```python')).to be_nil
      end

      it 'leaves a no python rule' do
        expect(of("No #{py}")).to be_nil
      end

      it 'names a system call after a ban' do
        expect(of(%(ban = system("#{perl}", f)))).to eq('perl')
      end

      it 'names a backtick run after a no' do
        expect(of("no = `#{perl} -e 1`")).to eq('perl')
      end

      it 'names a backtick run in a string after a no' do
        expect(of("puts \"no, \#{`#{py} x.py`}\"")).to eq('python')
      end

      it 'names a backtick run after a not in a sum' do
        expect(of("ok = \"Not found: \" + `#{py} x.py`")).to eq('python')
      end

      it 'names a dollar run after a no' do
        expect(of("no = $(#{py} x.py)")).to eq('python')
      end

      it 'names a percent run after a never' do
        expect(of("never %x(#{py} x.py)")).to eq('python')
      end

      it 'names a quoted run after a not' do
        expect(of(%(not "#{py} x.py"))).to eq('python')
      end

      it 'names a spawn after a ban' do
        expect(of("ban spawn('#{perl}')")).to eq('perl')
      end

      it 'leaves an exec in prose' do
        expect(of("use exec '#{py}' never")).to be_nil
      end

      it 'leaves a package after install' do
        expect(of("sudo apt install #{py} -y")).to be_nil
      end

      it 'leaves a package with a flag after brew install' do
        expect(of("brew install #{py} -v")).to be_nil
      end

      it 'leaves a package after apk add' do
        expect(of("apk add #{py} --no-cache")).to be_nil
      end

      it 'leaves a table row that ends with a python cell' do
        expect(of("| lang | #{bare}")).to be_nil
      end

      it 'leaves a table row with a python cell' do
        expect(of("| lang | #{bare} |")).to be_nil
      end

      it 'leaves a link to a python page' do
        expect(of("https://github.com/#{bare}")).to be_nil
      end
    end
  end
end
