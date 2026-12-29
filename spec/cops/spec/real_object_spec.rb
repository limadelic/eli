require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../../../cops/spec/real_object'

module RuboCop
  module Cop
    module Eli
      describe RealObject do
        include Spots

        let(:cop_config) { { 'Ours' => 'Eli' } }
        let(:config) do
          Config.new({ 'Eli/RealObject' => cop_config }, '.rubocop.yml')
        end
        let(:cop) { described_class.new(config) }

        def self.src(body, of = 'Eli::CLI')
          "RSpec.describe #{of}; #{body}"
        end

        def self.nested(body, of = 'Blocks')
          "module Eli; module Claude; module Md; class Blocks; " \
          "RSpec.describe #{of}; #{body}; end; end; end; end"
        end

        def self.local(body)
          "module Eli; module Claude; module Local; RSpec.describe Rows; " \
          "#{body}; end; end; end"
        end

        def self.kinds(body, of = 'Eli::Claude::Md::Blocks')
          "module Eli; module Kinds; RSpec.describe #{of}; #{body}; end; end"
        end

        def found(source)
          inspect_source(source).map(&:message)
        end

        def msg(name, subject)
          format('Real %s in the spec of %s; mock it with rr.', name, subject)
        end

        def real_msgs(classes, subject = 'Eli::Claude::Md::Blocks')
          classes.map { |name| msg(name, subject) }
        end

        def stub_msg(name)
          format(
            'Stub of the object under test: %s; mock its deps with rr.', name
          )
        end

        context 'accepts' do
          {
            'new of described class' => src('Eli::CLI.new(x)'),
            'colons of described' =>
              'RSpec.describe ::Eli::CLI; ::Eli::CLI.new(x)',
            'const in stub() is not a real dep' => src('stub(Eli::Lint).new'),
            'const in allow() is not a real dep' => src('allow(Eli::Git)'),
            'nested caps const read is a value' => src('Eli::Lint::LIMIT'),
            'const outside Ours' => src('RuboCop::Cop::Eli::StepList.new'),
            'nested caps .map is a value' => src('Eli::Lint::LIMITS.map'),
            'nested caps - is a value' =>
              src('Eli::Claude::Local::Scan::CHECKS - listed'),
            'nested caps .first is a value' => src('Eli::Lint::NAMES.first'),
            'nested const not ours' => src('IO.seek(x, IO::SEEK_SET)'),
            'File::NULL, not ours' => src('File::NULL.size'),
            'File.read is not ours' => src('File.read(x)'),
            'nested arg is a value' =>
              src('described_class.new(Eli::X::LIMIT)'),
            'stubbed arg' =>
              src('stub(Eli::Git); described_class.new(Eli::Git)'),
            'non-ours arg of described_class' =>
              src('described_class.new(File)'),
            'const in stub.proxy()' => src('stub.proxy(Eli::Git).new'),
            'let value is stubbed' => src('let(:sut) { x.new }; stub(sut).run'),
            'stubbed const call is not real' =>
              src('stub(Eli::Config::Disk).read(x)'),
            'mocked const .new is not real' =>
              src('mock(Eli::Kinds::Claude::Agent::Front).new(x)'),
            'const in dont_allow()' => src('dont_allow(Eli::X)'),
            'Object.new is not ours' => src('o = Object.new'),
            'Pathname() call is not a dep' => src("Pathname('/a')"),
            'short described class' => nested('Blocks.new(x)'),
            'short described_class' => nested('described_class.new(x)'),
            'short name stubbed' =>
              nested('stub(Text); described_class.new(Text)'),
            'short mock is not real' => nested('mock(Config).stack(1)'),
            'short name not in lib' => nested('StringScanner.new(x)'),
            'short described class as arg' =>
              nested('described_class.new(Blocks)')
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        context 'finds short names' do
          {
            'short real dep' =>
              [nested('Text.parse(x)'), 'Eli::Claude::Md::Text'],
            'short dep of a parent namespace' =>
              [nested('Config.new(x)'), 'Eli::Config'],
            'short dep as arg of described_class' =>
              [
                nested('described_class.new(Text)'),
                'Eli::Claude::Md::Text'
              ],
            'short name of a call that is no value' =>
              [kinds('Claude.run(1)'), 'Eli::Kinds::Claude']
          }.each do |name, (source, *classes)|
            it(name) { expect(found(source)).to eq(real_msgs(classes)) }
          end
        end

        context 'finds' do
          {
            'ours const .new' => [src('Eli::Lint.new(x)'), 'Eli::Lint'],
            'colons, ours .new' => [src('::Eli::Lint.new(x)'), 'Eli::Lint'],
            'ours safe nav' => [src('Eli::Git&.lines'), 'Eli::Git'],
            'in a let' => [src('let(:x) { Eli::Git.lines }'), 'Eli::Git'],
            'nested caps .new' =>
              [src('Eli::Lint::LIMIT.new'), 'Eli::Lint::LIMIT'],
            'two real deps in one line' =>
              [src('Eli::Lint.new(Eli::Git.lines)'), 'Eli::Lint', 'Eli::Git'],
            'real dep as arg' =>
              [src('described_class.new(Eli::Git)'), 'Eli::Git'],
            'arg of Eli::CLI.new' =>
              [src('Eli::CLI.new(Eli::Git)'), 'Eli::Git'],
            'dep given to the subject' =>
              [src('subject { 1 }; subject.new(Eli::Git)'), 'Eli::Git'],
            'dep given to a named subject' =>
              [src('subject(:sut) { 1 }; sut.new(Eli::Git)'), 'Eli::Git']
          }.each do |name, (source, *classes)|
            it(name) do
              expect(found(source)).to eq(real_msgs(classes, 'Eli::CLI'))
            end
          end
        end

        context 'finds by name in the module' do
          let(:owner) { 'Eli::Claude::Local::Rows' }

          {
            'short name' => [local('Row.new(x)'), 'Eli::Claude::Local::Row'],
            'plain path' => [
              local('Eli::Claude::Local::Row.new(x)'),
              'Eli::Claude::Local::Row'
            ],
            'one-line alias' => [
              local('Row = Claude::Local::Row; Row.new(x)'),
              'Eli::Claude::Local::Row'
            ]
          }.each do |name, (source, *classes)|
            it(name) do
              expect(found(source)).to eq(real_msgs(classes, owner))
            end
          end
        end

        context 'finds in another spec' do
          {
            'ours .run, other spec' =>
              [src('Eli::CLI.run', 'Eli::Lint'), 'Eli::CLI'],
            'described class as arg, other spec' =>
              [src('described_class.new(Eli::CLI)', 'Eli::Lint'), 'Eli::CLI'],
            'unlisted const .split' =>
              [src('Eli::VERSION.split', 'Eli::Lint'), 'Eli::VERSION'],
            'ours .new, other spec' =>
              [src('Eli::CLI.new(x)', 'Eli::Lint'), 'Eli::CLI']
          }.each do |name, (source, *classes)|
            it(name) do
              expect(found(source)).to eq(real_msgs(classes, 'Eli::Lint'))
            end
          end
        end

        context 'finds with no describe' do
          {
            'no describe' => 'Eli::Lint.new(x)',
            'text describe' => src('Eli::Lint.new(x)', "'a text'"),
            'nested describe' =>
              src('describe Eli::CLI; Eli::Lint.new(x)', "'a'")
          }.each do |name, source|
            it(name) do
              expect(found(source)).to eq([msg('Eli::Lint', 'this file')])
            end
          end
        end

        context 'finds stubs of described_class' do
          {
            'stub of described_class' => src('stub(described_class).lines'),
            'mock of described_class' => src('mock(described_class).lines'),
            'proxy of described_class' => src('proxy(described_class)'),
            'any_instance' => src('any_instance_of(described_class)'),
            'stub.proxy of described_class' =>
              src('stub.proxy(described_class).new'),
            'mock.proxy of described_class' =>
              src('mock.proxy(described_class).new')
          }.each do |name, source|
            it(name) do
              expect(found(source)).to eq([stub_msg('described_class')])
            end
          end
        end

        context 'finds stubs of a name' do
          {
            'stub of a class with the described name' =>
              [src('stub(Eli::Lint).lines { [] }', 'Eli::Lint'), 'Eli::Lint'],
            'stub(subject)' =>
              [src('stub(subject).lines { [] }', 'Eli::Lint'), 'subject'],
            'subject name' =>
              [src('subject(:x) { 1 }; stub(x)', 'Eli::Lint'), 'x'],
            'proxy of a class with the described name' =>
              [src('stub.proxy(Eli::Lint).new', 'Eli::Lint'), 'Eli::Lint']
          }.each do |name, (source, what)|
            it(name) { expect(found(source)).to eq([stub_msg(what)]) }
          end
        end

        context 'finds stubs of a let' do
          {
            'let of the described class' =>
              src('let(:sut) { described_class.new(x) }; stub(sut).run'),
            'let ours const' =>
              src('let!(:sut) { Eli::CLI.new(x) }; stub(sut).run')
          }.each do |name, source|
            it(name) { expect(found(source)).to eq([stub_msg('sut')]) }
          end
        end

        def self.inside(body)
          "module Eli; module Pr; class Run; " \
            "RSpec.describe Git do; #{body}; end; end; end; end"
        end

        context 'with the describe in a class' do
          let(:git) { 'Eli::Pr::Git' }

          {
            'accepts new of described class' =>
              [inside('Git.new(x)'), []],
            'finds a real dep by short name' =>
              [inside('Done.new(x)'), ['Eli::Pr::Done']]
          }.each do |name, (source, classes)|
            it(name) do
              expect(found(source)).to eq(real_msgs(classes, git))
            end
          end
        end

        def self.two(body, of = 'Rows')
          "module Eli; module Claude; module Md; RSpec.describe Bullet do; " \
            'end; end; end; ' \
            "module Claude; module Local; RSpec.describe #{of} do; #{body}; " \
            'end; end; end; end'
        end

        context 'with two describes in two modules' do
          {
            'real dep of the second describe' =>
              [
                two('Claude::Md::Walk.new(x)'),
                ['Eli::Claude::Md::Walk'],
                'Eli::Claude::Local::Rows'
              ],
            'short name of the second describe' =>
              [
                two('Lint.new(x)'), ['Eli::Claude::Local::Lint'],
                'Eli::Claude::Local::Rows'
              ],
            'described class of the second describe' =>
              [
                two('Claude::Md::Walk.new(x)', 'Eli::Claude::Md::Walk'),
                [], 'Eli::Claude::Md::Walk'
              ]
          }.each do |name, (source, classes, subject)|
            it(name) do
              expect(found(source)).to eq(real_msgs(classes, subject))
            end
          end
        end

        context 'with another namespace in the config' do
          let(:cop_config) { { 'Ours' => 'Dude' } }

          {
            'Eli const, Dude config' => src('Eli::Mars.new(x)', 'Dude::CLI')
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }

          {
            'Dude .new' => [src('Dude::Mars.new(x)', 'Dude::CLI'), 'Dude::Mars']
          }.each do |name, (source, *classes)|
            it(name) do
              expect(found(source)).to eq(real_msgs(classes, 'Dude::CLI'))
            end
          end
        end

        context 'with no namespace in the config' do
          let(:cop_config) { {} }

          {
            'no Ours config' => src('Eli::Mars.new(x)')
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
        end

        {
          'holds the place of a real call' =>
            [src('Eli::Lint.new(x)'), [[1, 25, 16]]],
          'holds the place of a real arg' =>
            [src('described_class.new(Eli::Git)'), [[1, 45, 8]]],
          'holds the place of a stub' =>
            [src('stub(described_class).lines'), [[1, 25, 21]]]
        }.each do |name, (source, spot)|
          it(name) { expect(spots(source)).to eq(spot) }
        end

        context 'with value classes in the config' do
          let(:cop_config) do
            {
              'Ours' => 'Eli',
              'Values' => [
                'Eli::Output::Finding', 'Eli::Claude::Local::Finding',
                'Eli::VERSION'
              ]
            }
          end

          {
            'listed const .new' => src('Eli::Output::Finding.new(x)'),
            'listed const .split' => src('Eli::VERSION.split'),
            'listed, leading colons' =>
              src('::Eli::Claude::Local::Finding.new(x)')
          }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }

          {
            'not listed' => [
              src('Eli::Claude::Local::Findings.new(x)'),
              'Eli::Claude::Local::Findings'
            ]
          }.each do |name, (source, *classes)|
            it(name) do
              expect(found(source)).to eq(real_msgs(classes, 'Eli::CLI'))
            end
          end
        end
      end
    end
  end
end
