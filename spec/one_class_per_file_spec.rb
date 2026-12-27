require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/one_class_per_file'

RSpec.describe RuboCop::Cop::Eli::OneClassPerFile do
  include RuboCop::RSpec::ExpectOffense

  let(:config) { RuboCop::Config.new('Eli/OneClassPerFile' => {}) }
  let(:cop) { described_class.new(config) }

  def found(source)
    inspect_source(source).map { |o| [o.column, o.column_length, o.message] }
  end

  msg = 'One class or module per file.'

  {
    flags: [
      [
        'flags a second sibling class',
        "class First; end\nclass Second; end",
        [6, 6]
      ],
      [
        'flags a class nested in a class that has a method',
        'class Outer; def run; end; class Inner; end; end',
        [33, 5]
      ],
      [
        'flags a class in a module that has a constant',
        'module Util; VERSION = 1; class Helper; end; end',
        [32, 6]
      ],
      [
        'flags a class in a module that has a class method',
        'module Util; def self.run; end; class Helper; end; end',
        [38, 6]
      ],
      [
        'flags a class nested in a subclass',
        'class Outer < Base; class Inner; end; end',
        [26, 5]
      ],
      [
        'flags a second class after a class with a method',
        "class Outer; def run; end; end\nclass Second; end",
        [6, 6]
      ]
    ],
    accepts: [
      [
        'accepts one class in nested modules',
        'module Outer; module Inner; class Only; end; end; end'
      ],
      [
        'accepts an empty error class inside a namespace',
        'module Eli; class Agents; class Error < StandardError; end; end; end'
      ],
      ['accepts an empty file', ''],
      [
        'accepts a module with only methods',
        'module Helpers; def self.run; end; def helper; end; end'
      ]
    ]
  }.each_value do |rows|
    rows.each do |name, source, *spots|
      it(name) { expect(found(source)).to eq(spots.map { |s| [*s, msg] }) }
    end
  end
end
