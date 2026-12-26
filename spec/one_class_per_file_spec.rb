require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/one_class_per_file'

RSpec.describe RuboCop::Cop::Eli::OneClassPerFile do
  include RuboCop::RSpec::ExpectOffense

  let(:config) { RuboCop::Config.new('Eli/OneClassPerFile' => {}) }
  let(:cop) { described_class.new(config) }

  def mark(column, width)
    "#{' ' * column}#{'^' * width} One class or module per file."
  end

  it 'flags a second sibling class' do
    expect_offense(<<~RUBY)
      class First; end
      class Second; end
      #{mark(6, 6)}
    RUBY
  end

  it 'flags a class nested in a class that has a method' do
    expect_offense(<<~RUBY)
      class Outer; def run; end; class Inner; end; end
      #{mark(33, 5)}
    RUBY
  end

  it 'flags a class in a module that has a constant' do
    expect_offense(<<~RUBY)
      module Util; VERSION = 1; class Helper; end; end
      #{mark(32, 6)}
    RUBY
  end

  it 'flags a class in a module that has a class method' do
    expect_offense(<<~RUBY)
      module Util; def self.run; end; class Helper; end; end
      #{mark(38, 6)}
    RUBY
  end

  it 'accepts one class in nested modules' do
    expect_no_offenses('module Outer; module Inner; class Only; end; end; end')
  end

  it 'accepts an empty error class inside a namespace' do
    expect_no_offenses(
      'module Eli; class Agents; class Error < StandardError; end; end; end'
    )
  end

  it 'accepts an empty file' do
    expect_no_offenses('')
  end

  it 'accepts a module with only methods' do
    expect_no_offenses(
      'module Helpers; def self.run; end; def helper; end; end'
    )
  end
end
