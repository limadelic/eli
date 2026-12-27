require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/real_object'

RSpec.describe RuboCop::Cop::Eli::RealObject do
  include RuboCop::RSpec::ExpectOffense

  let(:cop_config) { { 'Ours' => 'Eli' } }
  let(:config) { RuboCop::Config.new('Eli/RealObject' => cop_config) }
  let(:cop) { described_class.new(config) }
  let(:lint) { [msg('Eli::Lint', 'Eli::CLI')] }
  let(:git) { [msg('Eli::Git', 'Eli::CLI')] }

  def found(source)
    inspect_source(source).map(&:message)
  end

  def src(body)
    "RSpec.describe Eli::CLI; #{body}"
  end

  def msg(name, subject)
    format('Real %s in the spec of %s; mock it with rr.', name, subject)
  end

  def stub_msg(name)
    format('Stub of the object under test: %s; mock its deps with rr.', name)
  end

  context 'a call on a dependency' do
    let(:source) { src('Eli::Lint.new(x)') }

    it('finds it') { expect(found(source)).to eq(lint) }
  end

  context 'a call with no described class' do
    let(:source) { 'Eli::Lint.new(x)' }
    let(:want) { [msg('Eli::Lint', 'this file')] }

    it('finds it') { expect(found(source)).to eq(want) }
  end

  context 'a dependency behind two colons' do
    let(:source) { src('::Eli::Lint.new(x)') }

    it('finds it') { expect(found(source)).to eq(lint) }
  end

  context 'a dependency with safe navigation' do
    let(:source) { src('Eli::Git&.lines') }

    it('finds it') { expect(found(source)).to eq(git) }
  end

  context 'a dependency in a let' do
    let(:source) { src('let(:x) { Eli::Git.lines }') }

    it('finds it') { expect(found(source)).to eq(git) }
  end

  context 'two dependencies in one call' do
    let(:source) { src('Eli::Lint.new(Eli::Git.lines)') }

    it('finds each call once') { expect(found(source)).to eq(lint + git) }
  end

  context 'the described class' do
    let(:source) { src('Eli::CLI.new(x)') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'the described class behind two colons' do
    let(:source) { 'RSpec.describe ::Eli::CLI; ::Eli::CLI.new(x)' }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'a constant that is only an argument' do
    let(:source) { src('stub(Eli::Lint).new') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'a constant given to allow' do
    let(:source) { src('allow(Eli::Git)') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'a constant that is read' do
    let(:source) { src('Eli::Lint::LIMIT') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'a constant that is not ours' do
    let(:source) { src('RuboCop::Cop::Eli::StepList.new') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'a value constant with a method' do
    let(:source) { src('Eli::Lint::LIMITS.map') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'a value constant with a list' do
    let(:source) { src('Eli::Local::Scan::CHECKS - listed') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'a value constant with first' do
    let(:source) { src('Eli::Lint::NAMES.first') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'a constant of two levels' do
    let(:source) { src('IO.seek(x, IO::SEEK_SET)') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'File::NULL' do
    let(:source) { src('File::NULL.size') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'a call on a class of ours in another spec' do
    let(:source) { 'RSpec.describe Eli::Lint; Eli::CLI.run' }
    let(:want) { [msg('Eli::CLI', 'Eli::Lint')] }

    it('finds it') { expect(found(source)).to eq(want) }
  end

  context 'a class of ours as an argument' do
    let(:source) { 'RSpec.describe Eli::Lint; described_class.new(Eli::CLI)' }
    let(:want) { [msg('Eli::CLI', 'Eli::Lint')] }

    it('finds it') { expect(found(source)).to eq(want) }
  end

  context 'capitals directly under ours' do
    let(:source) { 'RSpec.describe Eli::Lint; Eli::VERSION.split' }
    let(:want) { [msg('Eli::VERSION', 'Eli::Lint')] }

    it('finds it') { expect(found(source)).to eq(want) }
  end

  context 'new on a constant of capitals' do
    let(:source) { 'RSpec.describe Eli::Lint; Eli::CLI.new(x)' }
    let(:want) { [msg('Eli::CLI', 'Eli::Lint')] }

    it('finds it') { expect(found(source)).to eq(want) }
  end

  context 'a describe with a text' do
    let(:source) { "RSpec.describe 'a text'; Eli::Lint.new(x)" }
    let(:want) { [msg('Eli::Lint', 'this file')] }

    it('names this file') { expect(found(source)).to eq(want) }
  end

  context 'a nested describe with a constant' do
    let(:source) { "RSpec.describe 'a'; describe Eli::CLI; Eli::Lint.new(x)" }
    let(:want) { [msg('Eli::Lint', 'this file')] }

    it('names this file') { expect(found(source)).to eq(want) }
  end

  context 'File' do
    let(:source) { src('File.read(x)') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'our class as an argument of described_class' do
    let(:source) { src('described_class.new(Eli::Git)') }

    it('finds it') { expect(found(source)).to eq(git) }
  end

  context 'our class as an argument of the described class' do
    let(:source) { src('Eli::CLI.new(Eli::Git)') }

    it('finds it') { expect(found(source)).to eq(git) }
  end

  context 'a value constant as an argument of described_class' do
    let(:source) { src('described_class.new(Eli::X::LIMIT)') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'our class stubbed in the file' do
    let(:source) { src('stub(Eli::Git); described_class.new(Eli::Git)') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'a plain class as an argument of described_class' do
    let(:source) { src('described_class.new(File)') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'a stub of described_class' do
    let(:source) { src('stub(described_class).lines') }
    let(:want) { [stub_msg('described_class')] }

    it('finds it') { expect(found(source)).to eq(want) }
  end

  context 'a stub of the constant the file describes' do
    let(:source) { 'RSpec.describe Eli::Lint; stub(Eli::Lint).lines { [] }' }

    it('finds it') { expect(found(source)).to eq([stub_msg('Eli::Lint')]) }
  end

  context 'a stub of subject' do
    let(:source) { 'RSpec.describe Eli::Lint; stub(subject).lines { [] }' }

    it('finds it') { expect(found(source)).to eq([stub_msg('subject')]) }
  end

  context 'a stub of the name of subject' do
    let(:source) { 'RSpec.describe Eli::Lint; subject(:x) { 1 }; stub(x)' }

    it('finds it') { expect(found(source)).to eq([stub_msg('x')]) }
  end

  context 'a mock of described_class' do
    let(:source) { src('mock(described_class).lines') }
    let(:want) { [stub_msg('described_class')] }

    it('finds it') { expect(found(source)).to eq(want) }
  end

  context 'a proxy of described_class' do
    let(:source) { src('proxy(described_class)') }
    let(:want) { [stub_msg('described_class')] }

    it('finds it') { expect(found(source)).to eq(want) }
  end

  context 'any_instance_of described_class' do
    let(:source) { src('any_instance_of(described_class)') }
    let(:want) { [stub_msg('described_class')] }

    it('finds it') { expect(found(source)).to eq(want) }
  end

  context 'a proxy of a stub of described_class' do
    let(:source) { src('stub.proxy(described_class).new') }
    let(:want) { [stub_msg('described_class')] }

    it('finds it') { expect(found(source)).to eq(want) }
  end

  context 'a proxy of a mock of described_class' do
    let(:source) { src('mock.proxy(described_class).new') }
    let(:want) { [stub_msg('described_class')] }

    it('finds it') { expect(found(source)).to eq(want) }
  end

  context 'a proxy of the constant the file describes' do
    let(:source) { 'RSpec.describe Eli::Lint; stub.proxy(Eli::Lint).new' }

    it('finds it') { expect(found(source)).to eq([stub_msg('Eli::Lint')]) }
  end

  context 'a proxy of a dependency' do
    let(:source) { src('stub.proxy(Eli::Git).new') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'new of subject with a dependency' do
    let(:source) { src('subject { 1 }; subject.new(Eli::Git)') }

    it('finds it') { expect(found(source)).to eq(git) }
  end

  context 'new of a named subject with a dependency' do
    let(:source) { src('subject(:sut) { 1 }; sut.new(Eli::Git)') }

    it('finds it') { expect(found(source)).to eq(git) }
  end

  context 'a stub of a let of described_class' do
    let(:source) { src('let(:sut) { described_class.new(x) }; stub(sut).run') }

    it('finds it') { expect(found(source)).to eq([stub_msg('sut')]) }
  end

  context 'a stub of a let of the described constant' do
    let(:source) { src('let!(:sut) { Eli::CLI.new(x) }; stub(sut).run') }

    it('finds it') { expect(found(source)).to eq([stub_msg('sut')]) }
  end

  context 'a stub of a let of another thing' do
    let(:source) { src('let(:sut) { x.new }; stub(sut).run') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'a stub of a dependency' do
    let(:source) { src('stub(Eli::Disk).read(x)') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'a mock of a dependency' do
    let(:source) { src('mock(Eli::Agent::Front).new(x)') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'dont_allow of a dependency' do
    let(:source) { src('dont_allow(Eli::X)') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'Object.new' do
    let(:source) { src('o = Object.new') }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'Pathname' do
    let(:source) { src("Pathname('/a')") }

    it('accepts it') { expect(found(source)).to eq([]) }
  end

  context 'with another namespace in the config' do
    let(:cop_config) { { 'Ours' => 'Dude' } }

    context 'a call on our class' do
      let(:source) { 'RSpec.describe Dude::CLI; Dude::Mars.new(x)' }
      let(:want) { [msg('Dude::Mars', 'Dude::CLI')] }

      it('finds it') { expect(found(source)).to eq(want) }
    end

    context 'a call on a class of another namespace' do
      let(:source) { 'RSpec.describe Dude::CLI; Eli::Mars.new(x)' }

      it('accepts it') { expect(found(source)).to eq([]) }
    end
  end

  context 'with no namespace in the config' do
    let(:cop_config) { {} }
    let(:source) { src('Eli::Mars.new(x)') }

    it('finds nothing') { expect(found(source)).to eq([]) }
  end

  context 'with value classes in the config' do
    let(:cop_config) do
      {
        'Ours' => 'Eli',
        'Values' => ['Eli::Fault', 'Eli::Local::Hit', 'Eli::VERSION']
      }
    end

    context 'a call on a listed value class' do
      let(:source) { src('Eli::Fault.new(x)') }

      it('accepts it') { expect(found(source)).to eq([]) }
    end

    context 'a call on a listed constant of capitals' do
      let(:source) { src('Eli::VERSION.split') }

      it('accepts it') { expect(found(source)).to eq([]) }
    end

    context 'a call on a listed value class behind two colons' do
      let(:source) { src('::Eli::Local::Hit.new(x)') }

      it('accepts it') { expect(found(source)).to eq([]) }
    end

    context 'a call on a class that is not listed' do
      let(:source) { src('Eli::Local::Hits.new(x)') }
      let(:want) { [msg('Eli::Local::Hits', 'Eli::CLI')] }

      it('finds it') { expect(found(source)).to eq(want) }
    end
  end
end
