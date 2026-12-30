require_relative '../../../support/port_check'

module RuboCop
  module Cop
    module Eli
      describe Port do
        include_context 'with port check'

        let(:port) { 'terminal' }

        context 'terminal finds with no Adapters' do
          {
            'bare puts' => ['puts(x)', 'puts'],
            'bare warn' => ['warn(x)', 'warn'],
            'bare exit!' => ['exit!(x)', 'exit!'],
            'self print' => ['self.print(x)', 'self.print'],
            'Kernel pp' => ['Kernel.pp(x)', 'Kernel.pp'],
            'Kernel gets' => ['Kernel.gets', 'Kernel.gets'],
            'stdout puts' => ['$stdout.puts(x)', '$stdout.puts'],
            'STDERR write' => ['STDERR.write(x)', 'STDERR.write'],
            'stdin gets' => ['$stdin.gets', '$stdin.gets'],
            'stdout as value' => ['run(out: $stdout)', '$stdout'],
            'stdout assigned' => ['$stdout = x', '$stdout'],
            'stdout swapped' =>
              ['$stdout, $stderr = a, b', '$stdout', '$stderr'],
            'STDIN as value' => ['run(in: STDIN)', 'STDIN'],
            'ARGV first' => ['ARGV.first', 'ARGV.first'],
            'ARGF read' => ['ARGF.read', 'ARGF.read'],
            'ARGV as value' => ['run(args: ARGV)', 'ARGV'],
            'IO console' => ['IO.console', 'IO.console'],
            'Readline call' => ['Readline.readline(x)', 'Readline.readline'],
            'Reline as value' => ['run(rl: Reline)', 'Reline'],
            'Readline history push' =>
              ['Readline::HISTORY.push(x)', 'Readline::HISTORY.push'],
            'Kernel value calls exit' =>
              ['def go(sh: Kernel); @sh.exit; end', 'Kernel']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'terminal accepts with no Adapters' do
          {
            'injected object' => '@out.puts(x)',
            'local object' => 'out.puts(x)',
            'own def' => 'def warn(x); end; warn(x)',
            'Mars puts' => 'Mars.puts(x)',
            'is_a STDOUT' => 'x.is_a?(STDOUT)',
            'string' => "'puts(x)'",
            'symbol' => ':STDOUT'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end
      end
    end
  end
end
