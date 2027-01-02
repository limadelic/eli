require_relative '../../../spec_helper'

module Eli
  module Claude
    module Project
      RSpec.describe Scan do
        def links(text)
          described_class.new(text, '.').links
            .map { |link| [link.line, link.target] }
        end

        def items(text)
          described_class.new(text, '.').items
            .map { |item| [item.line, item.mark] }
        end

        it 'reads a definition at the start of a paragraph' do
          expect(links("[x]: nope.md\n")).to eq([[1, 'nope.md']])
        end

        it 'reads a definition with a target in angle brackets' do
          expect(links("[a]: <b c.md>\n")).to eq([[1, 'b c.md']])
        end

        it 'reads a definition with its title on the next line' do
          expect(links("[x]:\n  nope.md\n  \"t\"\n")).to eq([[1, 'nope.md']])
        end

        it 'reads no definition inside a paragraph' do
          expect(links("text\n[x]: nope.md\n")).to eq([])
        end

        it 'reads a definition in a quote' do
          expect(links("> [x]: nope.md\n")).to eq([[1, 'nope.md']])
        end

        it 'reads an inline link across two lines' do
          expect(links("[x\nmore](nope.md)\n")).to eq([[1, 'nope.md']])
        end

        it 'reads a link on a later line of a paragraph' do
          expect(links("text\n[x](nope.md)\n")).to eq([[2, 'nope.md']])
        end

        it 'reads a link in a list item at its own line' do
          expect(links("- a\n  [x](nope.md)\n")).to eq([[2, 'nope.md']])
        end

        it 'reads a link in a heading at its line' do
          expect(links("# See [docs](docs.md)\n")).to eq([[1, 'docs.md']])
        end

        it 'skips a link in a fenced code block' do
          expect(links("```\n[x](nope.md)\n```\n")).to eq([])
        end

        it 'reads a link text with a code span that holds a bracket' do
          expect(links("[a `]` b](nope.md)\n")).to eq([[1, 'nope.md']])
        end

        it 'resolves an escape in the target' do
          expect(links("[x](nope\\.md)\n")).to eq([[1, 'nope.md']])
        end

        it 'takes the target of a link with spaces inside the parens' do
          expect(links("[x]( nope.md )\n")).to eq([[1, 'nope.md']])
        end

        it 'skips an image' do
          expect(links("![x](nope.md)\n")).to eq([])
        end

        it 'reads a bullet only at top level' do
          expect(items("- a\n  * b\n")).to eq([[1, '-']])
        end

        it 'reads a bullet with one space of indent' do
          expect(items(" * a\n")).to eq([[1, '*']])
        end

        it 'skips a thematic break' do
          expect(items("* * *\n")).to eq([])
        end

        it 'skips a number of ten digits' do
          expect(items("1234567890. a\n")).to eq([])
        end

        it 'reads a bullet after a BOM' do
          expect(items("\uFEFF* a\n")).to eq([[1, '*']])
        end
      end
    end
  end
end
