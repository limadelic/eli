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

  def msg(name, subject)
    format('Real %s in the spec of %s; mock it with rr.', name, subject)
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
      { 'Ours' => 'Eli', 'Values' => ['Eli::Fault', 'Eli::Local::Hit'] }
    end

    it 'accepts a call on a listed value class' do
      expect(found('RSpec.describe Eli::CLI; Eli::Fault.new(x)')).to eq([])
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
