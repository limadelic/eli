require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../../checks/trivial_new'

module RuboCop
  module Cop
    module Eli
      describe TrivialNew do
        include Spots

        let(:ruby_version) { 3.3 }
        let(:config) { Config.new('AllCops' => { 'DisplayCopNames' => false }) }
        let(:cop) { described_class.new(config) }
        let(:none) { [] }

        def found(source)
          inspect_source(source).map(&:message)
        end

        def wraps(name, call)
          format(described_class::MSG, name:, call:)
        end

        {
          'a positional param' =>
            ['def build(a) X.new(a) end', 'build', 'X.new'],
          'two positional params' =>
            ['def build(a, b) X.new(a, b) end', 'build', 'X.new'],
          'a keyword as shorthand' =>
            ['def build(a:) X.new(a:) end', 'build', 'X.new'],
          'a keyword as a: a' =>
            ['def build(a:) X.new(a: a) end', 'build', 'X.new'],
          'a splat' =>
            ['def build(*a) X.new(*a) end', 'build', 'X.new'],
          'a double splat' =>
            ['def build(**a) X.new(**a) end', 'build', 'X.new'],
          'a block' =>
            ['def build(&b) X.new(&b) end', 'build', 'X.new'],
          'the forward of three dots' =>
            ['def build(...) X.new(...) end', 'build', 'X.new'],
          'an anonymous splat' =>
            ['def c(*) = X.new(*)', 'c', 'X.new'],
          'an anonymous block' =>
            ['def d(&) = X.new(&)', 'd', 'X.new'],
          'an anonymous double splat with a param' =>
            ['def n(a, **) = X.new(a, **)', 'n', 'X.new'],
          'no params' =>
            ['def build; X.new; end', 'build', 'X.new'],
          'a mix of kinds' =>
            [
              'def build(a, *r, k:, **o, &b) X.new(a, *r, k: k, **o, &b) end',
              'build',
              'X.new'
            ],
          'a self method with a const' =>
            ['def self.build(a) X.new(a) end', 'build', 'X.new'],
          'a self method with self.class' =>
            [
              'def self.build(a) self.class.new(a) end',
              'build',
              'self.class.new'
            ],
          'a self method with a bare new' =>
            ['def self.build(a) new(a) end', 'build', 'new'],
          'a const with ::' =>
            ['def build(a) ::X.new(a) end', 'build', '::X.new'],
          'a positional param as a keyword' =>
            ['def row(line) Row.new(line: line) end', 'row', 'Row.new'],
          'two positional params as keywords' =>
            [
              'def row(line, text) Row.new(line: line, text: text) end',
              'row',
              'Row.new'
            ],
          'two positional params as shorthand keywords' =>
            [
              'def row(line, text) Row.new(line:, text:) end',
              'row',
              'Row.new'
            ]
        }.each do |title, (source, name, call)|
          it("errors on #{title}") do
            expect(found(source)).to eq([wraps(name, call)])
          end
        end

        {
          'a param added as an ivar' =>
            'def build(a) X.new(a, @b) end',
          'a param added as a const' =>
            'def build(a) X.new(a, Y) end',
          'a param added as a literal' =>
            'def build(a) X.new(a, 1) end',
          'a param added as a call' =>
            'def build(a) X.new(a, b) end',
          'a param left out' =>
            'def build(a, b) X.new(a) end',
          'another order' =>
            'def build(a, b) X.new(b, a) end',
          'a default value' =>
            'def build(a = 1) X.new(a) end',
          'a keyword default' =>
            'def build(a: 1) X.new(a:) end',
          'a second statement' =>
            'def build(a) log; X.new(a) end',
          'a chain after new' =>
            'def build(a) X.new(a).run end',
          'a block with a body' =>
            'def build(a) X.new(a) { |b| b } end',
          'initialize' =>
            'def initialize(a) X.new(a) end',
          'a receiver that is a variable' =>
            'def build(a) other.new(a) end',
          'a bare new in an instance def' =>
            'def build(a) new(a) end',
          'self.class.new in an instance def' =>
            'def build(a) self.class.new(a) end',
          'the offense method of Check' =>
            'def offense(row, text) Offense.new(line: row.line, ' \
            'id: self.class::ID, text:) end',
          'a keyword with another value' =>
            'def row(line, text) Row.new(line: 1, text: text) end',
          'keywords in another order' =>
            'def row(line, text) Row.new(text: text, line: line) end',
          'one keyword less' =>
            'def row(line, text) Row.new(line:) end',
          'one keyword more' =>
            'def row(line) Row.new(line: line, text: text) end',
          'a keyword with another name' =>
            'def row(line) Row.new(at: line) end',
          'an anonymous splat with no args' =>
            'def c(*) = X.new',
          'an anonymous double splat left out' =>
            'def n(a, **) = X.new(a)'
        }.each do |title, source|
          it("accepts #{title}") { expect(found(source)).to eq(none) }
        end

        let(:spot_source) { "x = 1\ndef build(a) X.new(a) end" }
        let(:spot) { [[2, 0, 25]] }

        it('holds the def') { expect(spots(spot_source)).to eq(spot) }
      end
    end
  end
end
