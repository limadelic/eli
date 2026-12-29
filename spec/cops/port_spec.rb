require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../../cops/port/port'

module RuboCop
  module Cop
    module Eli
      describe Port do
        let(:file) { 'lib/eli/cli.rb' }
        let(:cop_config) { {} }
        let(:config) { Config.new('Eli/Port' => cop_config) }
        let(:cop) { described_class.new(config) }
        let(:port) { 'commands' }

        def found(source)
          inspect_source(source, file).map(&:message)
        end

        def msgs(*things)
          things.map do |thing|
            format('%s port: %s outside its adapter.', port, thing)
          end
        end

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

          it('flags it') do
            expect(found(source)).to eq(msgs('Open3.capture2e'))
          end
        end

        context 'with an unknown port in Adapters' do
          let(:cop_config) do
            { 'Adapters' => { 'mars' => ['lib/eli/git.rb'] } }
          end
          let(:file) { 'lib/eli/git.rb' }
          let(:source) { 'Open3.capture2e(x)' }

          it('flags it') do
            expect(found(source)).to eq(msgs('Open3.capture2e'))
          end
        end

        context 'disk finds with no Adapters' do
          let(:port) { 'disk' }

          {
            'File read' => ['File.read(x)', 'File.read'],
            'File open with colons' => ['::File.open(x)', '::File.open'],
            'File as value' => ['run(io: File)', 'File'],
            'File as when body' => ['case x; when 1 then File; end', 'File'],
            'Dir glob' => ['Dir.glob(x)', 'Dir.glob'],
            'Dir as value' => ['run(dirs: Dir)', 'Dir'],
            'FileUtils call' => ['FileUtils.mv(a, b)', 'FileUtils.mv'],
            'FileUtils as value' => ['run(tools: FileUtils)', 'FileUtils'],
            'Tempfile new' => ['Tempfile.new(x)', 'Tempfile.new'],
            'Find find' => ['Find.find(x)', 'Find.find'],
            'Find prune' => ['Find.prune', 'Find.prune'],
            'Find class superclass' => ['class Find < File; end', 'File'],
            'FileTest call' => ['FileTest.exist?(x)', 'FileTest.exist?'],
            'File::Stat new' => ['File::Stat.new(x)', 'File::Stat.new'],
            'File::Stat as value' => ['run(stat: File::Stat)', 'File::Stat'],
            'File::Stat new stays disk' =>
              ['File::Stat.new(x)', 'File::Stat.new'],
            'IO read' => ['IO.read(x)', 'IO.read'],
            'IO copy_stream' => ['IO.copy_stream(x, y)', 'IO.copy_stream'],
            'bare open' => ['open(x)', 'open'],
            'Kernel open' => ['Kernel.open(x)', 'Kernel.open'],
            'Pathname glob' => ['Pathname.glob(x)', 'Pathname.glob'],
            'Pathname safe read' =>
              ['Pathname.new(x)&.read', 'Pathname.new(x).read'],
            'Pathname chain read' =>
              ['Pathname(x).join(y).read', 'Pathname(x).join(y).read'],
            'Pathname new exist' =>
              ['Pathname.new(x).exist?', 'Pathname.new(x).exist?'],
            'Pathname chain stops at first call' =>
              ['Pathname(x).read.lines', 'Pathname(x).read'],
            'Pathname chain through sub' =>
              ['Pathname(x).sub(a, b).read', 'Pathname(x).sub(a, b).read'],
            'YAML load_file' => ['YAML.load_file(x)', 'YAML.load_file'],
            'Psych safe_load_file' =>
              ['Psych.safe_load_file(x)', 'Psych.safe_load_file'],
            'JSON load_file' => ['JSON.load_file(x)', 'JSON.load_file'],
            'CSV read' => ['CSV.read(x)', 'CSV.read']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'disk accepts plain object methods on a Pathname' do
          let(:port) { 'disk' }

          {
            'equal' => 'Pathname.new(x) == y',
            'not equal' => 'Pathname.new(x) != y',
            'hash' => 'Pathname.new(x).hash',
            'eql' => 'Pathname.new(x).eql?(y)',
            'inspect' => 'Pathname.new(x).inspect',
            'is_a' => 'Pathname.new(x).is_a?(Pathname)',
            'nil' => 'Pathname.new(x).nil?',
            'dup' => 'Pathname.new(x).dup',
            'then' => 'Pathname.new(x).then { |p| p }',
            'tap' => 'Pathname.new(x).tap { |p| p }',
            'freeze' => 'Pathname.new(x).freeze'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'disk accepts with no Adapters' do
          let(:port) { 'disk' }

          {
            'File join' => 'File.join(a, b)',
            'File expand_path' => 'File.expand_path(x)',
            'File absolute_path' => 'File.absolute_path(x)',
            'File fnmatch' => 'File.fnmatch?(x, y)',
            'File constant' => 'File::SEPARATOR',
            'File NULL to_s' => 'File::NULL.to_s',
            'File SEPARATOR freeze' => 'File::SEPARATOR.freeze',
            'Mars File' => 'Mars::File.read(x)',
            'is_a File' => 'x.is_a?(File)',
            'Find class' => 'class Find; end',
            'Find subclass' => 'class Find < Base; end',
            'Find module' => 'module Find; end',
            'Find new' => 'Find.new(1)',
            'when File' => 'case x; when File then 1; end',
            'rescue File' => 'begin; x; rescue File; end',
            'Pathname new' => 'Pathname.new(x)',
            'Pathname call' => 'Pathname(x)',
            'Pathname join' => 'Pathname(x).join(y)',
            'Pathname to_s' => 'Pathname.new(x).to_s',
            'Pathname ascend then map' => 'Pathname.new(x).ascend.map(&:to_s)',
            'bare named local' => 'def go(bare); bare.open(x); end',
            'injected object' => '@disk.read(x)',
            'string' => "'File.read(x)'",
            'symbol' => ':File'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'with a disk adapter' do
          let(:cop_config) do
            { 'Adapters' => { 'disk' => ['lib/eli/disk.rb'] } }
          end
          let(:file) { 'lib/eli/disk.rb' }

          it('frees the file') { expect(found('File.read(x)')).to eq([]) }
        end

        context 'env finds with no Adapters' do
          let(:port) { 'env' }

          {
            'ENV fetch' => ['ENV.fetch(x)', 'ENV.fetch'],
            'ENV index' => ["ENV['X']", 'ENV.[]'],
            'ENV as value' => ['run(env: ENV)', 'ENV']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'env accepts with no Adapters' do
          let(:port) { 'env' }

          {
            'injected env' => '@env.fetch(x)',
            'string' => "'ENV.fetch(x)'"
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'home finds with no Adapters' do
          let(:port) { 'home' }

          {
            'Dir home' => ['Dir.home', 'Dir.home'],
            'Dir pwd' => ['Dir.pwd', 'Dir.pwd'],
            'Dir getwd' => ['Dir.getwd', 'Dir.getwd'],
            'Dir chdir' => ['Dir.chdir(x)', 'Dir.chdir'],
            'Etc getlogin' => ['Etc.getlogin', 'Etc.getlogin'],
            'Etc getpwuid' => ['Etc.getpwuid(x)', 'Etc.getpwuid'],
            'Pathname pwd' => ['Pathname.pwd', 'Pathname.pwd'],
            'expand_path with tilde' =>
              ["File.expand_path('~/x')", 'File.expand_path'],
            'expand_path tilde dir' =>
              ["File.expand_path('x', '~')", 'File.expand_path'],
            'Pathname tilde' =>
              [
                "Pathname.new('~/x').expand_path",
                "Pathname.new('~/x').expand_path"
              ],
            'Pathname call tilde' =>
              ["Pathname('~').expand_path", "Pathname('~').expand_path"]
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'home accepts with no Adapters' do
          let(:port) { 'home' }

          {
            'expand_path plain' => 'File.expand_path(x)',
            'expand_path absolute' => "File.expand_path('/tmp')",
            'Etc nprocessors' => 'Etc.nprocessors',
            'string' => "'Dir.home'"
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'processes finds with no Adapters' do
          let(:port) { 'processes' }

          {
            'bare fork' => ['fork', 'fork'],
            'Process fork' => ['Process.fork', 'Process.fork'],
            'Process pid' => ['Process.pid', 'Process.pid'],
            'Process kill' => ['Process.kill(x, y)', 'Process.kill'],
            'Process wait' => ['Process.wait', 'Process.wait'],
            'Process detach' => ['Process.detach(x)', 'Process.detach'],
            'Process getpgrp' => ['Process.getpgrp', 'Process.getpgrp'],
            'Process getpgid' => ['Process.getpgid(x)', 'Process.getpgid'],
            'Process value getpgrp' =>
              ['def go(pr: Process); @pr.getpgrp; end', 'Process'],
            'bare trap' => ['trap(x) { y }', 'trap'],
            'Signal trap' => ['Signal.trap(x) { y }', 'Signal.trap'],
            'bare at_exit' => ['at_exit { x }', 'at_exit'],
            'IO pipe' => ['IO.pipe', 'IO.pipe'],
            'pid gvar' => ['$$', '$$']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'processes accepts with no Adapters' do
          let(:port) { 'processes' }

          {
            'Process respond_to' => 'Process.respond_to?(x)',
            'Process singleton_class' => 'Process.singleton_class',
            'Process method' => 'Process.method(x)',
            'Process methods' => 'Process.methods',
            'Process inspect' => 'Process.inspect',
            'Process constant' => 'Process::CLOCK_MONOTONIC',
            'string' => "'Process.pid'"
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'processes leaves commands and clock calls to their ports' do
          let(:port) { 'processes' }
          let(:cop_config) { { 'Ports' => ['processes'] } }

          {
            'Process spawn' => 'Process.spawn(x)',
            'Process exec' => 'Process.exec(x)',
            'Process clock' => 'Process.clock_gettime(x)'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'network finds with no Adapters' do
          let(:port) { 'network' }

          {
            'Net::HTTP get' => ['Net::HTTP.get(x)', 'Net::HTTP.get'],
            'Net under Net::HTTP' =>
              ['Net::HTTP::Get.new(x)', 'Net::HTTP::Get.new'],
            'Net::SMTP' => ['Net::SMTP.new(x)', 'Net::SMTP.new'],
            'TCPSocket' => ['TCPSocket.new(x, y)', 'TCPSocket.new'],
            'TCPServer' => ['TCPServer.new(x)', 'TCPServer.new'],
            'UDPSocket' => ['UDPSocket.new', 'UDPSocket.new'],
            'UNIXSocket' => ['UNIXSocket.new(x)', 'UNIXSocket.new'],
            'UNIXServer' => ['UNIXServer.new(x)', 'UNIXServer.new'],
            'Socket' => ['Socket.tcp(x, y)', 'Socket.tcp'],
            'Addrinfo' => ['Addrinfo.tcp(x, y)', 'Addrinfo.tcp'],
            'Resolv' => ['Resolv.getaddress(x)', 'Resolv.getaddress'],
            'OpenSSL::SSL' =>
              ['OpenSSL::SSL::SSLSocket.new(x)', 'OpenSSL::SSL::SSLSocket.new'],
            'URI open' => ['URI.open(x)', 'URI.open'],
            'TCPSocket as value' => ['run(io: TCPSocket)', 'TCPSocket'],
            'Net::HTTP as default' =>
              ['def go(http: Net::HTTP); end', 'Net::HTTP'],
            'Net::SMTP as value' => ['run(smtp: Net::SMTP)', 'Net::SMTP'],
            'Socket option' => ['Socket::Option.int(x)', 'Socket::Option.int'],
            'Resolv class as value' => ['run(dns: Resolv::DNS)', 'Resolv::DNS'],
            'SSLSocket as value' =>
              ['run(sock: OpenSSL::SSL::SSLSocket)', 'OpenSSL::SSL::SSLSocket']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'network accepts with no Adapters' do
          let(:port) { 'network' }

          {
            'URI parse' => 'URI.parse(x)',
            'injected socket' => '@socket.connect(x)',
            'string' => "'TCPSocket.new(x)'",
            'rescue Net error' => 'begin; x; rescue Net::OpenTimeout; end',
            'File NULL value' => 'run(err: File::NULL)',
            'File SEPARATOR value' => 'run(sep: File::SEPARATOR)'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'random finds with no Adapters' do
          let(:port) { 'random' }

          {
            'SecureRandom hex' => ['SecureRandom.hex(8)', 'SecureRandom.hex'],
            'Random new' => ['Random.new(x)', 'Random.new'],
            'Random rand' => ['Random.rand(x)', 'Random.rand'],
            'bare rand' => ['rand(3)', 'rand'],
            'bare srand' => ['srand(1)', 'srand'],
            'Kernel rand' => ['Kernel.rand(3)', 'Kernel.rand'],
            'Kernel srand' => ['Kernel.srand(1)', 'Kernel.srand'],
            'sample' => ['x.sample', 'x.sample'],
            'shuffle' => ['x.shuffle', 'x.shuffle'],
            'sample with other args' => ['x.sample(2)', 'x.sample'],
            'Random Formatter' =>
              ['Random::Formatter.hex(x)', 'Random::Formatter.hex']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'random accepts with no Adapters' do
          let(:port) { 'random' }

          {
            'seeded sample' => 'x.sample(random: r)',
            'seeded shuffle' => 'x.shuffle(2, random: r)',
            'other rand' => 'x.rand(3)',
            'injected random' => '@random.rand(3)',
            'string' => "'rand(3)'"
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'terminal finds with no Adapters' do
          let(:port) { 'terminal' }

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
          let(:port) { 'terminal' }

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

        context 'with a terminal adapter' do
          let(:cop_config) do
            { 'Adapters' => { 'terminal' => ['lib/eli/cli.rb'] } }
          end

          it('frees the file') { expect(found('puts(x)')).to eq([]) }
        end

        context 'clock finds with no Adapters' do
          let(:port) { 'clock' }

          {
            'Time now' => ['Time.now', 'Time.now'],
            'Time new bare' => ['Time.new', 'Time.new'],
            'Date today' => ['Date.today', 'Date.today'],
            'DateTime now' => ['DateTime.now', 'DateTime.now'],
            'bare sleep' => ['sleep(1)', 'sleep'],
            'self sleep' => ['self.sleep(1)', 'self.sleep'],
            'Kernel sleep' => ['Kernel.sleep(1)', 'Kernel.sleep'],
            'Process clock' =>
              ['Process.clock_gettime(x)', 'Process.clock_gettime'],
            'Timeout timeout' => ['Timeout.timeout(1)', 'Timeout.timeout'],
            'Kernel safe sleep' => ['Kernel&.sleep(1)', 'Kernel.sleep'],
            'Kernel value safe sleep' =>
              ['def go(sh: Kernel); @sh&.sleep(1); end', 'Kernel'],
            'Kernel local safe sleep' =>
              ['def go(sh: Kernel); sh&.sleep(1); end', 'Kernel'],
            'Kernel in a local' => ['sh = Kernel; sh.sleep(1)', 'Kernel'],
            'Kernel in an ivar' => ['@sh = Kernel; @sh.sleep(1)', 'Kernel'],
            'Time in a local' => ['clock = Time; clock.now', 'Time'],
            'Time as value' => ['run(clock: Time)', 'Time'],
            'Date as value' => ['run(clock: Date)', 'Date'],
            'DateTime as value' => ['run(clock: DateTime)', 'DateTime'],
            'Kernel value sleeps' =>
              ['def go(sh: Kernel); @sh.sleep(1); end', 'Kernel'],
            'Kernel value sleeps through ivar' =>
              [
                'def go(sh: Kernel); @clock = sh; @clock.sleep(1); end',
                'Kernel'
              ],
            'Process value clock' =>
              ['def go(pr: Process); @pr.clock_gettime(x); end', 'Process']
          }.each do |name, (source, *things)|
            it(name) { expect(found(source)).to eq(msgs(*things)) }
          end
        end

        context 'taken Kernel for two ports' do
          let(:source) { 'def go(sh: Kernel); @sh.sleep(1); @sh.exit; end' }
          let(:offense) do
            'terminal and clock port: Kernel outside its adapter.'
          end

          it('one offense for all ports') do
            expect(found(source)).to eq([offense])
          end

          context 'with an adapter of both ports' do
            let(:cop_config) do
              {
                'Adapters' => {
                  'terminal' => ['lib/eli/cli.rb'],
                  'clock' => ['lib/eli/cli.rb']
                }
              }
            end

            it('frees the file') { expect(found(source)).to eq([]) }
          end
        end

        context 'taken Kernel with calls of no port' do
          let(:source) { 'def go(sh: Kernel); @sh.foo(x); end' }
          let(:offense) { 'commands port: Kernel outside its adapter.' }

          it('falls back to commands') do
            expect(found(source)).to eq([offense])
          end
        end

        context 'with Ports of only commands' do
          let(:cop_config) { { 'Ports' => ['commands'] } }

          it('reports commands') do
            expect(found('system(x)')).to eq(msgs('system'))
          end

          it('skips a clock call') { expect(found('sleep(1)')).to eq([]) }

          it('skips a clock value') do
            expect(found('run(clock: Time)')).to eq([])
          end

          {
            'skips a taken Kernel of clock' =>
              'def go(sh: Kernel); @sh.sleep(1); end',
            'skips a taken Kernel of two off ports' =>
              'def go(sh: Kernel); @sh.sleep(1); @sh.exit; end'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'with a blank Ports' do
          let(:cop_config) { { 'Ports' => nil } }
          let(:offense) { 'clock port: sleep outside its adapter.' }

          it('reports commands') do
            expect(found('system(x)')).to eq(msgs('system'))
          end

          it('reports clock') { expect(found('sleep(1)')).to eq([offense]) }
        end

        context 'clock accepts with no Adapters' do
          let(:port) { 'clock' }

          {
            'Time at' => 'Time.at(x)',
            'Time parse' => 'Time.parse(x)',
            'Time new with args' => 'Time.new(2020, 1, 1)',
            'Time local' => 'Time.local(2020)',
            'Date new' => 'Date.new(2020)',
            'Date parse' => 'Date.parse(x)',
            'injected sleep' => '@clock.sleep(1)',
            'is_a Time' => 'x.is_a?(Time)',
            'Time in a list' => 'run(classes: [Date, Time])',
            'own def sleep' => 'def sleep(x); end; sleep(x)'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'with a clock adapter' do
          let(:cop_config) do
            { 'Adapters' => { 'clock' => ['lib/eli/cli.rb'] } }
          end

          it('frees the file') { expect(found('sleep(1)')).to eq([]) }
        end
      end
    end
  end
end
