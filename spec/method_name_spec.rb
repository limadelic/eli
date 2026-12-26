require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/method_name'

RSpec.describe RuboCop::Cop::Eli::MethodName do
  include RuboCop::RSpec::ExpectOffense

  let(:cop_config) { { 'Allowed' => [] } }
  let(:config) { RuboCop::Config.new('Eli/MethodName' => cop_config) }
  let(:cop) { described_class.new(config) }

  def found(source)
    inspect_source(source).map { |o| [o.message, o.severity.name] }
  end

  def long(name)
    [format(described_class::LONG, name, name.length), :warning]
  end

  def many(name)
    [format(described_class::WORDS, name, name.count('_') + 1), :error]
  end

  it 'accepts one word at any length' do
    expect(found('def verylongsinglewordname; end')).to eq([])
  end

  it 'accepts two words up to 12 characters' do
    expect(found('def bad_patterns; end')).to eq([])
  end

  it 'warns on two words over 12 characters' do
    expect(found('def pattern_faults; end'))
      .to eq([long('pattern_faults')])
  end

  it 'errors on three words' do
    expect(found('def check_each_file; end'))
      .to eq([many('check_each_file')])
  end

  it 'errors on three words in a self method' do
    expect(found('def self.check_each_file; end'))
      .to eq([many('check_each_file')])
  end

  it 'does not count a leading underscore' do
    expect(found('def _check_one; end')).to eq([])
    expect(found('def _bad_patterns; end')).to eq([])
  end

  it 'does not count a ending mark' do
    expect(found('def bad_patterns?; end')).to eq([])
    expect(found('def bad_patterns=(value); end')).to eq([])
  end

  it 'counts the name without its ending mark' do
    expect(found('def pattern_faults?; end'))
      .to eq([long('pattern_faults')])
  end

  it 'checks an attr_reader name' do
    expect(found('attr_reader :pattern_faults'))
      .to eq([long('pattern_faults')])
  end

  it 'checks an attr_accessor name' do
    expect(found('attr_accessor :check_each_file'))
      .to eq([many('check_each_file')])
  end

  it 'checks an attr_writer name' do
    expect(found('attr_writer :pattern_faults'))
      .to eq([long('pattern_faults')])
  end

  it 'checks a let name' do
    expect(found('let(:pattern_faults) { 1 }'))
      .to eq([long('pattern_faults')])
  end

  it 'checks a let! name' do
    expect(found('let!(:pattern_faults) { 1 }'))
      .to eq([long('pattern_faults')])
  end

  it 'checks a subject name' do
    expect(found('subject(:pattern_faults) { 1 }'))
      .to eq([long('pattern_faults')])
  end

  it 'checks a define_method symbol name' do
    expect(found('define_method(:check_each_file) { }'))
      .to eq([many('check_each_file')])
  end

  it 'accepts a define_method string name that is short' do
    expect(found("define_method('bad_patterns') { }")).to eq([])
  end

  it 'skips a define_method name that is not a literal' do
    expect(found('define_method(name) { }')).to eq([])
  end

  context 'with a name in Allowed' do
    let(:cop_config) { { 'Allowed' => ['check_each_file'] } }

    it 'accepts the allowed name' do
      expect(found('def check_each_file; end')).to eq([])
    end
  end
end
