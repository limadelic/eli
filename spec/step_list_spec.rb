require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/step_list'

RSpec.describe RuboCop::Cop::Eli::StepList do
  include RuboCop::RSpec::ExpectOffense

  let(:home) { 'features/support/eli_steps.rb' }

  let(:cop_config) do
    {
      'File' => home,
      'Steps' => [
        { 'keyword' => 'When', 'pattern' => '^> (.+)$' },
        { 'keyword' => 'Given', 'pattern' => '^I am (.+)$' }
      ]
    }
  end
  let(:config) { RuboCop::Config.new('Eli/StepList' => cop_config) }
  let(:cop) { described_class.new(config) }

  let(:list) { RuboCop::Cop::Eli::StepList }

  def messages(source, file = home)
    inspect_source(source, file).map(&:message)
  end

  it 'accepts a listed step in its file' do
    expect(messages('When(/^> (.+)$/) { }')).to eq([])
  end

  it 'accepts a listed step in its file as a string keyword' do
    expect(messages('Given(/^I am (.+)$/) { }')).to eq([])
  end

  it 'flags a listed step in another file' do
    expect(messages('When(/^> (.+)$/) { }', 'spec/x_spec.rb'))
      .to eq([format(list::LIST, '^> (.+)$')])
  end

  it 'flags a listed step in lib' do
    expect(messages('Given(/^I am (.+)$/) { }', 'lib/x.rb'))
      .to eq([format(list::LIST, '^I am (.+)$')])
  end

  it 'flags the slash step as an unknown step' do
    expect(messages('When(%r{^/(.+)$}) { }'))
      .to eq([format(list::LIST, '^/(.+)$')])
  end

  it 'flags a listed pattern under another keyword' do
    expect(messages('Then(/^> (.+)$/) { }'))
      .to eq([format(list::LIST, '^> (.+)$')])
  end

  it 'flags a string pattern that is not listed' do
    expect(messages("Given('I am moon') { }"))
      .to eq([format(list::LIST, 'I am moon')])
  end

  it 'flags a pattern made in a loop' do
    source = '%w[a b].each { |s| Given(s) { } }'
    expect(messages(source)).to eq([list::LITERAL])
  end

  it 'flags an interpolated pattern' do
    expect(messages('Given("I am #{x}") { }')).to eq([list::LITERAL])
  end

  it 'flags a pattern that is twice in the file' do
    source = "When(/^> (.+)$/) { }\nWhen(/^> (.+)$/) { }"
    expect(messages(source)).to eq([format(list::TWICE, '^> (.+)$')])
  end

  it 'counts a regex with a slash escape as its plain text' do
    source = "When(/^\\/(.+)$/) { }\nWhen(%r{^/(.+)$}) { }"
    expected = [
      format(list::LIST, '^/(.+)$'),
      format(list::TWICE, '^/(.+)$')
    ]
    expect(messages(source)).to eq(expected)
  end

  context 'with a slash pattern in the list' do
    let(:cop_config) do
      {
        'File' => home,
        'Steps' => [{ 'keyword' => 'When', 'pattern' => '^/(.+)$' }]
      }
    end

    it 'takes a slash escape and a %r slash as the same step' do
      expect(messages('When(/^\/(.+)$/) { }')).to eq([])
      expect(messages('When(%r{^/(.+)$}) { }')).to eq([])
    end
  end

  it 'accepts a listed step through the Cucumber DSL' do
    source = 'Cucumber::Glue::Dsl.Given(/^I am (.+)$/) { }'
    expect(messages(source)).to eq([])
  end

  it 'flags an unknown step through the Cucumber DSL' do
    source = 'Cucumber::Glue::Dsl.When(%r{^/(.+)$}) { }'
    expect(messages(source)).to eq([format(list::LIST, '^/(.+)$')])
  end

  it 'passes hooks and parameter types' do
    source = <<~RUBY
      Before { }
      After { }
      Around { |_s, block| block.call }
      ParameterType(name: 'x', regexp: /x/) { |x| x }
      World(Module.new)
    RUBY
    expect(messages(source)).to eq([])
  end
end
