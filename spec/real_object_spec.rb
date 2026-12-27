require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/real_object'

RSpec.describe RuboCop::Cop::Eli::RealObject do
  include RuboCop::RSpec::ExpectOffense

  let(:cop_config) { { 'Ours' => 'Eli' } }
  let(:config) { RuboCop::Config.new('Eli/RealObject' => cop_config) }
  let(:cop) { described_class.new(config) }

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

  it 'finds a call on a dependency' do
    expect(found('RSpec.describe Eli::CLI; Eli::Lint.new(x)'))
      .to eq([msg('Eli::Lint', 'Eli::CLI')])
  end

  it 'finds a call on a dependency with no described class' do
    expect(found('Eli::Lint.new(x)')).to eq([msg('Eli::Lint', 'this file')])
  end

  it 'finds a dependency behind two colons' do
    expect(found('RSpec.describe Eli::CLI; ::Eli::Lint.new(x)'))
      .to eq([msg('Eli::Lint', 'Eli::CLI')])
  end

  it 'finds a dependency with safe navigation' do
    expect(found('RSpec.describe Eli::CLI; Eli::Git&.lines'))
      .to eq([msg('Eli::Git', 'Eli::CLI')])
  end

  it 'finds a dependency in a let' do
    expect(found('RSpec.describe Eli::CLI; let(:x) { Eli::Git.lines }'))
      .to eq([msg('Eli::Git', 'Eli::CLI')])
  end

  it 'finds each call once' do
    expect(found('RSpec.describe Eli::CLI; Eli::Lint.new(Eli::Git.lines)'))
      .to eq([msg('Eli::Lint', 'Eli::CLI'), msg('Eli::Git', 'Eli::CLI')])
  end

  it 'accepts a call on the described class' do
    expect(found('RSpec.describe Eli::CLI; Eli::CLI.new(x)')).to eq([])
  end

  it 'accepts a call on the described class behind two colons' do
    expect(found('RSpec.describe ::Eli::CLI; ::Eli::CLI.new(x)')).to eq([])
  end

  it 'accepts a constant that is only an argument' do
    expect(found('RSpec.describe Eli::CLI; stub(Eli::Lint).new')).to eq([])
  end

  it 'accepts a constant given to allow' do
    expect(found('RSpec.describe Eli::CLI; allow(Eli::Git)')).to eq([])
  end

  it 'accepts a constant that is read' do
    expect(found('RSpec.describe Eli::CLI; Eli::Lint::LIMIT')).to eq([])
  end

  it 'accepts a constant that is not ours' do
    expect(found('RSpec.describe Eli::CLI; RuboCop::Cop::Eli::StepList.new'))
      .to eq([])
  end

  it 'accepts a value constant with a method' do
    expect(found('RSpec.describe Eli::CLI; Eli::Lint::LIMITS.map')).to eq([])
  end

  it 'accepts a value constant with a list' do
    expect(found('RSpec.describe Eli::CLI; Eli::Local::Scan::CHECKS - listed'))
      .to eq([])
  end

  it 'accepts a value constant with first' do
    expect(found('RSpec.describe Eli::CLI; Eli::Lint::NAMES.first')).to eq([])
  end

  it 'finds a call on a class of ours in another spec' do
    expect(found('RSpec.describe Eli::Lint; Eli::CLI.run'))
      .to eq([msg('Eli::CLI', 'Eli::Lint')])
  end

  it 'finds a class of ours as an argument' do
    expect(found('RSpec.describe Eli::Lint; described_class.new(Eli::CLI)'))
      .to eq([msg('Eli::CLI', 'Eli::Lint')])
  end

  it 'finds a call on capitals directly under ours' do
    expect(found('RSpec.describe Eli::Lint; Eli::VERSION.split'))
      .to eq([msg('Eli::VERSION', 'Eli::Lint')])
  end

  it 'finds new on a constant of capitals' do
    expect(found('RSpec.describe Eli::Lint; Eli::CLI.new(x)'))
      .to eq([msg('Eli::CLI', 'Eli::Lint')])
  end

  it 'names this file when the describe has a text' do
    expect(found("RSpec.describe 'a text'; Eli::Lint.new(x)"))
      .to eq([msg('Eli::Lint', 'this file')])
  end

  it 'names this file when a nested describe has a constant' do
    expect(found("RSpec.describe 'a'; describe Eli::CLI; Eli::Lint.new(x)"))
      .to eq([msg('Eli::Lint', 'this file')])
  end

  it 'accepts File' do
    expect(found('RSpec.describe Eli::CLI; File.read(x)')).to eq([])
  end

  it 'finds our class as an argument of described_class' do
    expect(found('RSpec.describe Eli::CLI; described_class.new(Eli::Git)'))
      .to eq([msg('Eli::Git', 'Eli::CLI')])
  end

  it 'finds our class as an argument of the described class' do
    expect(found('RSpec.describe Eli::CLI; Eli::CLI.new(Eli::Git)'))
      .to eq([msg('Eli::Git', 'Eli::CLI')])
  end

  it 'accepts a value constant as an argument of described_class' do
    expect(found('RSpec.describe Eli::CLI; described_class.new(Eli::X::LIMIT)'))
      .to eq([])
  end

  context 'with our class stubbed in the file' do
    let(:src) { 'RSpec.describe Eli::CLI; stub(Eli::Git)' }

    it 'accepts our class as an argument of described_class' do
      expect(found("#{src}; described_class.new(Eli::Git)")).to eq([])
    end
  end

  it 'accepts a plain class as an argument of described_class' do
    expect(found('RSpec.describe Eli::CLI; described_class.new(File)'))
      .to eq([])
  end

  it 'finds a stub of described_class' do
    expect(found('RSpec.describe Eli::CLI; stub(described_class).lines'))
      .to eq([stub_msg('described_class')])
  end

  it 'finds a stub of the constant the file describes' do
    expect(found('RSpec.describe Eli::Lint; stub(Eli::Lint).lines { [] }'))
      .to eq([stub_msg('Eli::Lint')])
  end

  it 'finds a stub of subject' do
    expect(found('RSpec.describe Eli::Lint; stub(subject).lines { [] }'))
      .to eq([stub_msg('subject')])
  end

  it 'finds a stub of the name of subject' do
    expect(found('RSpec.describe Eli::Lint; subject(:x) { 1 }; stub(x)'))
      .to eq([stub_msg('x')])
  end

  it 'finds a mock of described_class' do
    expect(found('RSpec.describe Eli::CLI; mock(described_class).lines'))
      .to eq([stub_msg('described_class')])
  end

  it 'finds a proxy of described_class' do
    expect(found('RSpec.describe Eli::CLI; proxy(described_class)'))
      .to eq([stub_msg('described_class')])
  end

  it 'finds any_instance_of described_class' do
    expect(found('RSpec.describe Eli::CLI; any_instance_of(described_class)'))
      .to eq([stub_msg('described_class')])
  end

  it 'finds a proxy of a stub of described_class' do
    expect(found('RSpec.describe Eli::CLI; stub.proxy(described_class).new'))
      .to eq([stub_msg('described_class')])
  end

  it 'finds a proxy of a mock of described_class' do
    expect(found('RSpec.describe Eli::CLI; mock.proxy(described_class).new'))
      .to eq([stub_msg('described_class')])
  end

  it 'finds a proxy of the constant the file describes' do
    expect(found('RSpec.describe Eli::Lint; stub.proxy(Eli::Lint).new'))
      .to eq([stub_msg('Eli::Lint')])
  end

  it 'accepts a proxy of a dependency' do
    expect(found('RSpec.describe Eli::CLI; stub.proxy(Eli::Git).new')).to eq([])
  end

  it 'finds new of subject with a dependency' do
    expect(found(src('subject { 1 }; subject.new(Eli::Git)')))
      .to eq([msg('Eli::Git', 'Eli::CLI')])
  end

  it 'finds new of a named subject with a dependency' do
    expect(found(src('subject(:sut) { 1 }; sut.new(Eli::Git)')))
      .to eq([msg('Eli::Git', 'Eli::CLI')])
  end

  it 'finds a stub of a let of described_class' do
    expect(found(src('let(:sut) { described_class.new(x) }; stub(sut).run')))
      .to eq([stub_msg('sut')])
  end

  it 'finds a stub of a let of the described constant' do
    expect(found(src('let!(:sut) { Eli::CLI.new(x) }; stub(sut).run')))
      .to eq([stub_msg('sut')])
  end

  it 'accepts a stub of a let of another thing' do
    expect(found(src('let(:sut) { x.new }; stub(sut).run'))).to eq([])
  end

  it 'accepts a stub of a dependency' do
    expect(found('RSpec.describe Eli::CLI; stub(Eli::Disk).read(x)')).to eq([])
  end

  it 'accepts a mock of a dependency' do
    expect(found('RSpec.describe Eli::CLI; mock(Eli::Agent::Front).new(x)'))
      .to eq([])
  end

  it 'accepts dont_allow of a dependency' do
    expect(found('RSpec.describe Eli::CLI; dont_allow(Eli::X)')).to eq([])
  end

  it 'accepts Object.new' do
    expect(found('RSpec.describe Eli::CLI; o = Object.new')).to eq([])
  end

  it 'accepts Pathname' do
    expect(found("RSpec.describe Eli::CLI; Pathname('/a')")).to eq([])
  end

  context 'with another namespace in the config' do
    let(:cop_config) { { 'Ours' => 'Dude' } }

    it 'finds a call on our class' do
      expect(found('RSpec.describe Dude::CLI; Dude::Mars.new(x)'))
        .to eq([msg('Dude::Mars', 'Dude::CLI')])
    end

    it 'accepts a call on a class of another namespace' do
      expect(found('RSpec.describe Dude::CLI; Eli::Mars.new(x)')).to eq([])
    end
  end

  context 'with no namespace in the config' do
    let(:cop_config) { {} }

    it 'finds nothing' do
      expect(found('RSpec.describe Eli::CLI; Eli::Mars.new(x)')).to eq([])
    end
  end

  context 'with value classes in the config' do
    let(:cop_config) do
      {
        'Ours' => 'Eli',
        'Values' => ['Eli::Fault', 'Eli::Local::Hit', 'Eli::VERSION']
      }
    end

    it 'accepts a call on a listed value class' do
      expect(found('RSpec.describe Eli::CLI; Eli::Fault.new(x)')).to eq([])
    end

    it 'accepts a call on a listed constant of capitals' do
      expect(found('RSpec.describe Eli::CLI; Eli::VERSION.split')).to eq([])
    end

    it 'accepts a call on a listed value class behind two colons' do
      expect(found('RSpec.describe Eli::CLI; ::Eli::Local::Hit.new(x)'))
        .to eq([])
    end

    it 'finds a call on a class that is not listed' do
      expect(found('RSpec.describe Eli::CLI; Eli::Local::Hits.new(x)'))
        .to eq([msg('Eli::Local::Hits', 'Eli::CLI')])
    end
  end
end
