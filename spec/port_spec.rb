require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/port'

RSpec.describe RuboCop::Cop::Eli::Port do
  include RuboCop::RSpec::ExpectOffense

  let(:file) { 'lib/eli/cli.rb' }
  let(:cop_config) { {} }
  let(:config) { RuboCop::Config.new('Eli/Port' => cop_config) }
  let(:cop) { described_class.new(config) }

  def found(source)
    inspect_source(source, file).map(&:message)
  end

  def msgs(*things)
    things.map do |thing|
      format('commands port: %s outside its adapter.', thing)
    end
  end

  context 'finds with no Adapters' do
    {
      'Open3 call' => ['Open3.capture2e(x)', 'Open3.capture2e'],
      'Open3 with colons' => ['::Open3.capture2e(x)', '::Open3.capture2e'],
      'Open3 capture3, one offense' => ['Open3.capture3(x)', 'Open3.capture3'],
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
      'Process as value' => ['run(sh: Process)', 'Process']
    }.each do |name, (source, *things)|
      it(name) { expect(found(source)).to eq(msgs(*things)) }
    end
  end

  context 'accepts with no Adapters' do
    {
      'injected object' => '@shell.system(x)',
      'local object' => 'shell.popen(x)',
      'Mars Open3' => 'Mars::Open3.capture2e(x)',
      'Process clock' => 'Process.clock_gettime(x)',
      'Process pid' => 'Process.pid',
      'Kernel puts' => 'Kernel.puts(x)',
      'require' => "require 'open3'",
      'string' => "'system(x)'",
      'regex' => '/Open3/',
      'symbol' => ':Open3',
      'comment' => '# Open3.capture2e(x)',
      'def system' => 'def system(x); end',
      'bare call of own def' => 'def spawn(x); end; spawn(x)'
    }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
  end

  context 'with an adapter of commands' do
    let(:cop_config) do
      { 'Adapters' => { 'commands' => ['lib/eli/git.rb'] } }
    end
    let(:file) { 'lib/eli/git.rb' }

    {
      'adapter Open3 call' => 'Open3.capture2e(x)',
      'adapter backticks' => '`ls`',
      'adapter Kernel value' => 'run(sh: Kernel)'
    }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
  end

  context 'with a glob adapter of commands' do
    let(:cop_config) do
      { 'Adapters' => { 'commands' => ['lib/eli/**/*.rb'] } }
    end
    let(:file) { 'lib/eli/x/git.rb' }

    it('frees the file') { expect(found('IO.popen(x)')).to eq([]) }
  end

  context 'with an adapter in another file' do
    let(:cop_config) do
      { 'Adapters' => { 'commands' => ['lib/eli/git.rb'] } }
    end
    let(:source) { 'Open3.capture2e(x)' }

    it('flags it') { expect(found(source)).to eq(msgs('Open3.capture2e')) }
  end

  context 'with an unknown port in Adapters' do
    let(:cop_config) do
      { 'Adapters' => { 'mars' => ['lib/eli/git.rb'] } }
    end
    let(:file) { 'lib/eli/git.rb' }
    let(:source) { 'Open3.capture2e(x)' }

    it('flags it') { expect(found(source)).to eq(msgs('Open3.capture2e')) }
  end
end
