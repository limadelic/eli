require_relative '../../../support/port_check'

module RuboCop
  module Cop
    module Eli
      describe Port do
        include_context 'with port check'

        let(:port) { 'commands' }

        context 'finds with no Adapters' do
          {
            'Open3 call' => ['Open3.capture2e(x)', 'Open3.capture2e'],
            'Open3 with colons' =>
              ['::Open3.capture2e(x)', '::Open3.capture2e'],
            'Open3 safe call' => ['Open3&.capture2e(x)', 'Open3.capture2e'],
            'Open3 capture3, one offense' =>
              ['Open3.capture3(x)', 'Open3.capture3'],
            'Open3 as value' => ['run(shell: Open3)', 'Open3'],
            'PTY call' => ['PTY.spawn(x)', 'PTY.spawn'],
            'bare system' => ['system(x)', 'system'],
            'self spawn' => ['self.spawn(x)', 'self.spawn'],
            'Kernel exec' => ['Kernel.exec(x)', 'Kernel.exec'],
            'Process spawn' => ['Process.spawn(x)', 'Process.spawn'],
            'IO popen' => ['IO.popen(x)', 'IO.popen'],
            'bare popen' => ['popen(x)', 'popen'],
            'backticks' => ['`ls`', 'backticks'],
            'percent x' => ['%x(ls)', 'backticks'],
            'heredoc backticks' => ["x = <<~`SH`\n  ls\nSH", 'backticks'],
            'Kernel backticks' => ['Kernel.`(x)', 'backticks'],
            'Kernel as value' => ['run(sh: Kernel)', 'Kernel'],
            'Process as value' => ['run(sh: Process)', 'Process'],
            'Kernel value calls system' =>
              ['def go(sh: Kernel); @sh.system(x); end', 'Kernel']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'accepts with no Adapters' do
          {
            'injected object' => '@shell.system(x)',
            'local object' => 'shell.popen(x)',
            'Mars Open3' => 'Mars::Open3.capture2e(x)',
            'require' => "require 'open3'",
            'string' => "'system(x)'",
            'regex' => '/Open3/',
            'symbol' => ':Open3',
            'comment' => '# Open3.capture2e(x)',
            'def system' => 'def system(x); end',
            'bare call of own def' => 'def spawn(x); end; spawn(x)'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end
      end
    end
  end
end
