require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../cops/one_class_per_file'

module RuboCop
  module Cop
    module Eli
      describe OneClassPerFile do
        let(:ruby_version) { 3.3 }
        let(:config) { Config.new('Eli/OneClassPerFile' => {}) }
        let(:cop) { described_class.new(config) }

        def found(source)
          inspect_source(source)
            .map { |o| [o.column, o.column_length, o.message] }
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
            ],
            [
              'flags a plain def beside a class',
              'module Reader; def helper; end; class Text; end; end',
              [38, 4]
            ],
            [
              'flags an endless def with no self beside a class',
              'module Reader; def lines(...) = Text.lines(...); ' \
                'class Text; end; end',
              [55, 4]
            ],
            [
              'flags two modules that hold only defs',
              'module Util; def self.x = 1; end; ' \
                'module Tools; def self.y = 2; end',
              [41, 5]
            ],
            [
              'flags a second class beside a door',
              'module Door; def self.x = 1; class Text; end; end; ' \
                'class Second; end',
              [57, 6]
            ],
            [
              'flags a multi-line endless def beside a class',
              "module Reader; def self.x(...) =\n" \
                "  Text.x(...); class Text; end; end",
              [21, 4]
            ]
          ],
          accepts: [
            [
              'accepts one class in nested modules',
              'module Outer; module Inner; class Only; end; end; end'
            ],
            [
              'accepts an empty error class inside a namespace',
              'module Eli; class Agents; ' \
                'class Error < StandardError; end; end; end'
            ],
            ['accepts an empty file', ''],
            [
              'accepts a module with only methods',
              'module Helpers; def self.run; end; def helper; end; end'
            ],
            [
              'accepts a door of endless class methods beside a class',
              'module Reader; def self.x(...) = Text.x(...); ' \
                'class Text; end; end'
            ],
            [
              'accepts a door of two endless class methods beside a module',
              'module Reader; def self.a = 1; def self.b = 2; ' \
                'module Text; end; end'
            ]
          ]
        }.each_value do |rows|
          rows.each do |name, source, *spots|
            it(name) do
              expect(found(source)).to eq(spots.map { |s| [*s, msg] })
            end
          end
        end
      end
    end
  end
end
