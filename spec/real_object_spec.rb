require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/real_object'

RSpec.describe RuboCop::Cop::Eli::RealObject do
  include RuboCop::RSpec::ExpectOffense

  let(:cop_config) { { 'Ours' => 'Eli' } }
  let(:config) { RuboCop::Config.new('Eli/RealObject' => cop_config) }
  let(:cop) { described_class.new(config) }

  def self.src(body, of = 'Eli::CLI')
    "RSpec.describe #{of}; #{body}"
  end

  def found(source)
    inspect_source(source).map(&:message)
  end

  def msg(name, subject)
    format('Real %s in the spec of %s; mock it with rr.', name, subject)
  end

  def real_msgs(classes, subject)
    classes.map { |name| msg(name, subject) }
  end

  def stub_msg(name)
    format('Stub of the object under test: %s; mock its deps with rr.', name)
  end

  context 'accepts' do
    {
      'described' => src('Eli::CLI.new(x)'),
      'two colons' => 'RSpec.describe ::Eli::CLI; ::Eli::CLI.new(x)',
      'argument' => src('stub(Eli::Lint).new'),
      'allow' => src('allow(Eli::Git)'),
      'read const' => src('Eli::Lint::LIMIT'),
      'not ours' => src('RuboCop::Cop::Eli::StepList.new'),
      'value method' => src('Eli::Lint::LIMITS.map'),
      'value list' => src('Eli::Local::Scan::CHECKS - listed'),
      'value first' => src('Eli::Lint::NAMES.first'),
      'two levels' => src('IO.seek(x, IO::SEEK_SET)'),
      'File::NULL' => src('File::NULL.size'),
      'File' => src('File.read(x)'),
      'value arg' => src('described_class.new(Eli::X::LIMIT)'),
      'stubbed' => src('stub(Eli::Git); described_class.new(Eli::Git)'),
      'plain arg' => src('described_class.new(File)'),
      'proxy dep' => src('stub.proxy(Eli::Git).new'),
      'let other' => src('let(:sut) { x.new }; stub(sut).run'),
      'stub dep' => src('stub(Eli::Disk).read(x)'),
      'mock dep' => src('mock(Eli::Agent::Front).new(x)'),
      'dont_allow' => src('dont_allow(Eli::X)'),
      'Object.new' => src('o = Object.new'),
      'Pathname' => src("Pathname('/a')")
    }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
  end

  context 'finds' do
    {
      'dependency' => [src('Eli::Lint.new(x)'), 'Eli::Lint'],
      'dep colons' => [src('::Eli::Lint.new(x)'), 'Eli::Lint'],
      'safe nav' => [src('Eli::Git&.lines'), 'Eli::Git'],
      'in a let' => [src('let(:x) { Eli::Git.lines }'), 'Eli::Git'],
      'two' => [src('Eli::Lint.new(Eli::Git.lines)'), 'Eli::Lint', 'Eli::Git'],
      'as arg' => [src('described_class.new(Eli::Git)'), 'Eli::Git'],
      'arg of CLI' => [src('Eli::CLI.new(Eli::Git)'), 'Eli::Git'],
      'new sub' => [src('subject { 1 }; subject.new(Eli::Git)'), 'Eli::Git'],
      'named' => [src('subject(:sut) { 1 }; sut.new(Eli::Git)'), 'Eli::Git']
    }.each do |name, (source, *classes)|
      it(name) { expect(found(source)).to eq(real_msgs(classes, 'Eli::CLI')) }
    end
  end

  context 'finds in another spec' do
    {
      'other spec' => [src('Eli::CLI.run', 'Eli::Lint'), 'Eli::CLI'],
      'arg' => [src('described_class.new(Eli::CLI)', 'Eli::Lint'), 'Eli::CLI'],
      'capitals' => [src('Eli::VERSION.split', 'Eli::Lint'), 'Eli::VERSION'],
      'new cap' => [src('Eli::CLI.new(x)', 'Eli::Lint'), 'Eli::CLI']
    }.each do |name, (source, *classes)|
      it(name) { expect(found(source)).to eq(real_msgs(classes, 'Eli::Lint')) }
    end
  end

  context 'finds with no describe' do
    {
      'no describe' => 'Eli::Lint.new(x)',
      'text describe' => src('Eli::Lint.new(x)', "'a text'"),
      'nested describe' => src('describe Eli::CLI; Eli::Lint.new(x)', "'a'")
    }.each do |name, source|
      it(name) { expect(found(source)).to eq([msg('Eli::Lint', 'this file')]) }
    end
  end

  context 'finds stubs of described_class' do
    {
      'stub' => src('stub(described_class).lines'),
      'mock' => src('mock(described_class).lines'),
      'proxy desc' => src('proxy(described_class)'),
      'any_instance' => src('any_instance_of(described_class)'),
      'proxy stub' => src('stub.proxy(described_class).new'),
      'proxy mock' => src('mock.proxy(described_class).new')
    }.each do |name, source|
      it(name) { expect(found(source)).to eq([stub_msg('described_class')]) }
    end
  end

  context 'finds stubs of a name' do
    {
      'lint' => [src('stub(Eli::Lint).lines { [] }', 'Eli::Lint'), 'Eli::Lint'],
      'subject' => [src('stub(subject).lines { [] }', 'Eli::Lint'), 'subject'],
      'subject name' => [src('subject(:x) { 1 }; stub(x)', 'Eli::Lint'), 'x'],
      'proxy' => [src('stub.proxy(Eli::Lint).new', 'Eli::Lint'), 'Eli::Lint']
    }.each do |name, (source, what)|
      it(name) { expect(found(source)).to eq([stub_msg(what)]) }
    end
  end

  context 'finds stubs of a let' do
    {
      'let' => src('let(:sut) { described_class.new(x) }; stub(sut).run'),
      'let const' => src('let!(:sut) { Eli::CLI.new(x) }; stub(sut).run')
    }.each do |name, source|
      it(name) { expect(found(source)).to eq([stub_msg('sut')]) }
    end
  end

  context 'with another namespace in the config' do
    let(:cop_config) { { 'Ours' => 'Dude' } }

    {
      'other' => src('Eli::Mars.new(x)', 'Dude::CLI')
    }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }

    {
      'ours' => [src('Dude::Mars.new(x)', 'Dude::CLI'), 'Dude::Mars']
    }.each do |name, (source, *classes)|
      it(name) { expect(found(source)).to eq(real_msgs(classes, 'Dude::CLI')) }
    end
  end

  context 'with no namespace in the config' do
    let(:cop_config) { {} }

    {
      'nothing' => src('Eli::Mars.new(x)')
    }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }
  end

  context 'with value classes in the config' do
    let(:cop_config) do
      {
        'Ours' => 'Eli',
        'Values' => ['Eli::Fault', 'Eli::Local::Hit', 'Eli::VERSION']
      }
    end

    {
      'listed' => src('Eli::Fault.new(x)'),
      'listed const' => src('Eli::VERSION.split'),
      'listed two' => src('::Eli::Local::Hit.new(x)')
    }.each { |name, source| it(name) { expect(found(source)).to eq([]) } }

    {
      'not listed' => [src('Eli::Local::Hits.new(x)'), 'Eli::Local::Hits']
    }.each do |name, (source, *classes)|
      it(name) { expect(found(source)).to eq(real_msgs(classes, 'Eli::CLI')) }
    end
  end
end
