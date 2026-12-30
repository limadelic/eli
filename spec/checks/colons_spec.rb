require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../../checks/colons'

module RuboCop
  module Cop
    module Eli
      describe Colons do
        let(:file) { 'lib/eli.rb' }
        let(:cop_config) { { 'Outside' => %w[Errno File Psych] } }
        let(:port_config) do
          { 'Adapters' => { 'commands' => ['lib/eli/git.rb'] } }
        end
        let(:config) do
          Config.new('Eli/Colons' => cop_config, 'Eli/Port' => port_config)
        end
        let(:cop) { described_class.new(config) }

        def found(source)
          inspect_source(source, file).map(&:message)
        end

        def spec_in(body)
          "module Eli; module Local; describe Rows do; #{body}; end; end; end"
        end

        context 'finds each outermost path' do
          {
            'nested path, one offense' => [
              'class X; Dude::Job::Find; end',
              'no ::, alias it at the top: Find = Dude::Job::Find'
            ],
            'colons root' => ['::File', 'no ::, ::File'],
            'one name root in a call' => ['::Bar.new(x)', 'no ::, write Bar'],
            'one name root as a superclass in a module' => [
              'module Eli; class A < ::Bar; end; end', 'no ::, write Bar'
            ],
            'superclass in a call' => [
              'class A < Struct.new(Dude::Base); end',
              'no ::, include Dude or alias it at the top: Base = Dude::Base'
            ],
            'Outside parent outside adapter' =>
              ['class A < Errno::ENOENT; end', 'no ::, Errno::ENOENT'],
            'Outside psych parent outside adapter' =>
              ['class X < Psych::Handler; end', 'no ::, Psych::Handler'],
            'class name' => [
              'class A::B; end',
              'no ::, include A or alias it at the top: B = A::B'
            ],
            'scoped assignment' => [
              'A::B = 1',
              'no ::, include A or alias it at the top: B = A::B'
            ],
            'nested scoped assignment, one offense' => [
              'A::B::C = 1',
              'no ::, alias it at the top: C = A::B::C'
            ],
            'Outside assignment outside adapter' =>
              ['File::FOO = 1', 'no ::, File::FOO'],
            'parameter default' => [
              'class X; def go(x = Dude::Job); end; end',
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'hidden const' =>
              ['Missing = Errno::ENOENT', 'no ::, Errno::ENOENT'],
            'self.class with two names' =>
              ['self.class::A::B', 'no ::, self.class::A::B'],
            'self with two names' => ['self::A::B', 'no ::, self::A::B'],
            'other.class root' => ['other.class::ID', 'no ::, other.class::ID'],
            'klass root' => ['klass::ID', 'no ::, klass::ID'],
            'Ruby name outside adapter' =>
              ['Errno::ENOENT', 'no ::, Errno::ENOENT'],
            'our name as receiver' => [
              'class X; Dude::Job.find(x); end',
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ]
          }.each do |name, (source, *expected)|
            it(name) { expect(found(source)).to eq(expected) }
          end
        end

        context 'finds an alias that is not at the top' do
          {
            'after a method' => [
              "class A\n  def go; end\n  Job = Dude::Job\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'inside a method' => [
              "class A\n  def go\n    Dude::Job.new\n  end\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'after a constant' => [
              "class A\n  X = 1\n  Job = Dude::Job\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'inside a call' => [
              "class A\n  Job = Dude::Job.new\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'over two lines' => [
              "class A\n  Job =\n    Dude::Job\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'with a leading colons' => [
              "class A\n  Job = ::Dude::Job\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'Outside alias outside adapter' => [
              "class A\n  Bad = Errno::ENOENT\nend",
              'no ::, Errno::ENOENT'
            ],
            'after a def self in module' => [
              "module A\n  def self.go; end\n  Job = Dude::Job\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'after module_function and a def' => [
              'module A; module_function; def go; end; Job = Dude::Job; end',
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ]
          }.each do |name, (source, *expected)|
            it(name) { expect(found(source)).to eq(expected) }
          end
        end

        context 'accepts a script with no module' do
          {
            'path with no module' => 'Dude::Launch::Boot.new(ARGV).run',
            'alias at the top of a script' => 'Job = Dude::Job'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'accepts with no colons' do
          {
            'plain const' => 'Dude',
            'method call' => 'Dude.job(x)',
            'string' => "'Dude::Job'",
            'symbol' => ':Dude',
            'comment' => '# Dude::Job',
            'self.class root' => 'self.class::RULE',
            'self root' => 'self::RULE'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'finds a parent class of ours' do
          {
            'parent in class' => [
              'class A < Dude::Base; end',
              'no ::, include Dude or alias it at the top: Base = Dude::Base'
            ],
            'parent in module' => [
              'module A; class B < Dude::Base; end; end',
              'no ::, include Dude or alias it at the top: Base = Dude::Base'
            ],
            'parent with three names' => [
              'class A < Dude::Job::Find; end',
              'no ::, alias it at the top: Find = Dude::Job::Find'
            ]
          }.each do |name, (source, *expected)|
            it(name) { expect(found(source)).to eq(expected) }
          end
        end

        context 'finds a parent named as the class' do
          {
            'same name' => [
              'class Bullet < Row::Bullet; end',
              'no ::, rename Bullet, then include Row or alias it at the top'
            ],
            'same name in a module' => [
              'module A; class Bullet < Row::Bullet; end; end',
              'no ::, rename Bullet, then include Row or alias it at the top'
            ],
            'same name with three names' => [
              'class Bullet < Dude::Job::Bullet; end',
              'no ::, rename Bullet, then alias it at the top'
            ],
            'same name with a leading colons' => [
              'class Bar < ::Bar; end', 'no ::, write Bar'
            ]
          }.each do |name, (source, *expected)|
            it(name) { expect(found(source)).to eq(expected) }
          end
        end

        context 'accepts an alias at the top' do
          {
            'alias in class' => "class A\n  Job = Dude::Job\nend",
            'alias in module' => "module A\n  Job = Dude::Job\nend",
            'alias after include' =>
              "class A\n  include Dude\n  Job = Dude::Job\nend",
            'alias after extend' =>
              "class A\n  extend Dude\n  Job = Dude::Job\nend",
            'alias after alias' =>
              "class A\n  Rig = Dude::Rig\n  Job = Dude::Job\nend",
            'alias of three names' => "class A\n  Job = Dude::Job::Find\nend",
            'alias alone on one line' => 'class A; Job = Dude::Job; end',
            'alias before def self' =>
              "module A\n  Job = Dude::Job\n  def self.go; end\nend",
            'alias after module_function' =>
              "module A\n  module_function\n  Job = Dude::Job\nend",
            'alias after module_function and extend' =>
              'module A; extend self; module_function; Job = Dude::Job; end'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'accepts an include with a path at the top' do
          {
            'include in class' => "class A\n  include Dude::Job\nend",
            'include in module' => "module A\n  include Dude::Job\nend",
            'two includes' =>
              "class A\n  include Dude::Job\n  include Dude::Rig\nend",
            'include then alias' =>
              "class A\n  include Dude::Job\n  Rig = Dude::Rig\nend",
            'extend with a path' => "class A\n  extend Dude::Job\nend"
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'finds an include with a path that is not at the top' do
          {
            'include after a method' => [
              "class A\n  def go; end\n  include Dude::Job\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'include with a call on the path' => [
              "class A\n  include Dude::Job.new(x)\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'include inside a call' => [
              "class A\n  include foo(Dude::Job)\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'include with a leading colons' => [
              "class A\n  include ::Dude::Job\nend",
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'include of an Outside name' => [
              "class A\n  include Errno::ENOENT\nend",
              'no ::, Errno::ENOENT'
            ]
          }.each do |name, (source, *expected)|
            it(name) { expect(found(source)).to eq(expected) }
          end
        end

        context 'with an adapter of commands' do
          let(:file) { 'lib/eli/git.rb' }

          {
            'adapter Ruby name' => 'Errno::ENOENT',
            'adapter Ruby default' => 'def go(x = File::SEPARATOR); end',
            'adapter colons root' => '::File',
            'adapter Outside assignment' => 'File::FOO = 1',
            'adapter Outside alias' => "class A\n  Bad = Errno::ENOENT\nend",
            'adapter Outside parent' => 'class A < Errno::ENOENT; end'
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }

          {
            'adapter our name' => [
              'class X; Dude::Job::Find; end',
              'no ::, alias it at the top: Find = Dude::Job::Find'
            ],
            'adapter other name' => [
              'class X; Mars::Job.run; end',
              'no ::, include Mars or alias it at the top: Job = Mars::Job'
            ],
            'adapter klass root' => ['klass::ID', 'no ::, klass::ID']
          }.each do |name, (source, *expected)|
            it(name) { expect(found(source)).to eq(expected) }
          end
        end

        context 'in a spec of modules' do
          let(:file) { 'spec/eli/claude/local/rows_spec.rb' }

          {
            'other folder is free' =>
              ['stub(Settings::SettingsFile).new(path)'],
            'short name in reach' => [
              'Local::Rows', 'no ::, Local::Rows is in reach: Rows'
            ],
            'long name in reach' => [
              'Eli::Config::Stack',
              'no ::, Eli::Config::Stack is in reach: Config::Stack'
            ],
            'full name in reach' => [
              'Eli::Claude::Local::Rows',
              'no ::, Eli::Claude::Local::Rows is in reach: Claude::Local::Rows'
            ],
            'leading colons stay' => [
              '::Local::Rows',
              'no ::, include Local or alias it at the top: ' \
                'Rows = Local::Rows'
            ],
            'parent in reach stays' => [
              'class Rows < Local::Rows; end',
              'no ::, Local::Rows is in reach: Rows'
            ],
            'klass root stays' => ['klass::ID', 'no ::, klass::ID'],
            'Outside name stays' => ['Errno::ENOENT', 'no ::, Errno::ENOENT']
          }.each do |name, (body, *expected)|
            it(name) { expect(found(spec_in(body))).to eq(expected) }
          end
        end

        context 'in a spec of a folder module' do
          let(:file) { 'spec/eli/claude/local/rows_spec.rb' }

          {
            'module with two names' => [
              'module Eli::Claude::Local; describe Rows do; ' \
                'Local::Rows; end; end',
              'no ::, alias it at the top: Local = Eli::Claude::Local',
              'no ::, Local::Rows is in reach: Rows'
            ],
            'module with two names, long path' => [
              'module Eli::Claude::Local; Eli::Config::Stack; end',
              'no ::, alias it at the top: Local = Eli::Claude::Local',
              'no ::, Eli::Config::Stack is in reach: Config::Stack'
            ]
          }.each do |name, (source, *expected)|
            it(name) { expect(found(source)).to eq(expected) }
          end
        end

        context 'in a spec of a sibling module' do
          let(:file) { 'spec/eli/local/claude/chars_spec.rb' }

          {
            'a full name that a nearer module shadows is free' => [
              "module Eli; module Local; module Claude\n" \
              '  RSpec.describe Chars do; ' \
              "Text = Eli::Claude::Md::Text; end\n" \
              'end; end; end'
            ]
          }.each do |name, (source, *expected)|
            it(name) { expect(found(source)).to eq(expected) }
          end
        end

        context 'in a spec of the module of a full name' do
          let(:file) { 'spec/eli/claude/md/text_spec.rb' }

          {
            'full name in its own module' => [
              'module Eli; module Claude; RSpec.describe Md do; ' \
              'Eli::Claude::Md::Text; end; end; end',
              'no ::, Eli::Claude::Md::Text is in reach: ' \
              'Md::Text'
            ]
          }.each do |name, (source, *expected)|
            it(name) { expect(found(source)).to eq(expected) }
          end
        end

        context 'in a spec of three modules' do
          let(:file) { 'spec/eli/claude/run_spec.rb' }

          {
            'folder of the nest is in reach' => [
              'module Eli; module Claude; ' \
                'RSpec.describe Run do; Claude::Run; end; end; end',
              'no ::, Claude::Run is in reach: Run'
            ],
            'module of the nest is in reach' => [
              'module Eli; module Claude; module Md; RSpec.describe Text do; ' \
                'Claude::Md::Text; end; end; end; end',
              'no ::, Claude::Md::Text is in reach: Text'
            ]
          }.each do |name, (source, *expected)|
            it(name) { expect(found(source)).to eq(expected) }
          end
        end

        context 'in a spec of a module that repeats a name' do
          let(:file) { 'spec/eli/local/rows_spec.rb' }

          {
            'an outer module does not shadow a nearer one' => [
              'module Eli; module Local; module Claude; module Local; ' \
              'Local::Claude::Rows; end; end; end; end',
              'no ::, Local::Claude::Rows is in reach: Claude::Rows'
            ],
            'the shortest name past a real shadow is free' => [
              'module Eli; module Local; module Md; module Claude; ' \
              'Local::Claude::Rows; end; end; end; end'
            ]
          }.each do |name, (source, *expected)|
            it(name) { expect(found(source)).to eq(expected) }
          end
        end

        context 'in a spec with no module' do
          let(:file) { 'spec/eli/rows_spec.rb' }

          {
            'own name is free' => ['Dude::Job.new(path)'],
            'class around is free' => ["class Rows\n  Dude::Job.new(path)\nend"]
          }.each do |name, (source, *expected)|
            it(name) { expect(found(source)).to eq(expected) }
          end
        end

        context 'in a spec with described_class' do
          let(:file) { 'spec/eli/claude/local/lists_spec.rb' }

          {
            'described_class name is free' =>
              ['let(:lists) { described_class::LISTS }', []],
            'described_class name of two names stays' => [
              'described_class::A::B',
              ['no ::, described_class::A::B']
            ]
          }.each do |name, (body, expected)|
            it(name) { expect(found(spec_in(body))).to eq(expected) }
          end
        end

        context 'in a file that is not a spec' do
          let(:file) { 'lib/eli/claude/local/rows.rb' }

          {
            'own name reported' => [
              'Dude::Job.new(path)',
              'no ::, include Dude or alias it at the top: Job = Dude::Job'
            ],
            'described_class name reported' => [
              'described_class::NAME',
              'no ::, described_class::NAME'
            ]
          }.each do |name, (body, *expected)|
            it(name) { expect(found(spec_in(body))).to eq(expected) }
          end
        end

        context 'with a second file in lib of an adapter' do
          let(:file) { 'lib/eli/hub.rb' }
          let(:port_config) do
            {
              'Adapters' => {
                'commands' => ['lib/eli/git.rb', 'lib/eli/hub.rb']
              }
            }
          end

          it('flags an Outside name') do
            expect(found('Errno::ENOENT')).to eq(['no ::, Errno::ENOENT'])
          end
        end

        context 'with a plain adapter of commands' do
          let(:port_config) do
            { 'Adapters' => { 'commands' => ['lib/eli.rb'] } }
          end

          it('frees the Ruby name') { expect(found('Errno::ENOENT')).to eq([]) }
        end

        context 'with a glob in lib of commands' do
          let(:port_config) do
            { 'Adapters' => { 'commands' => ['lib/*.rb'] } }
          end

          it('flags the Ruby name') do
            expect(found('Errno::ENOENT')).to eq(['no ::, Errno::ENOENT'])
          end
        end
      end
    end
  end
end
