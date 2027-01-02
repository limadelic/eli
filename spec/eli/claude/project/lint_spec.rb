require_relative '../../../spec_helper'

module Eli
  module Claude
    module Project
      RSpec.describe Lint do
        let(:file) { '/proj/CLAUDE.md' }
        let(:readable) { true }
        let(:template) { Object.new }
        let(:disk) { Object.new }
        let(:want) { ['1 link nope.md does not exist', '2 bullet * must be -'] }
        let(:dead) { ['1 link nope.md does not exist'] }

        before do
          stub(template).value('bullets', 'mark') { '-' }
          stub(template).value('size') { 200 }
          stub(disk).readable?(file) { readable }
          stub(disk).exist?(anything) { |path| path == '/proj/here.md' }
        end

        def lint(text)
          stub(disk).read(file) { text }
          described_class.new(file, template, disk).findings.map do |finding|
            finding.to_s.delete_prefix("#{file}:")
          end
        end

        it 'flags a top level bullet with another mark' do
          expect(lint("* one\n")).to eq(['1 bullet * must be -'])
        end

        it 'flags a numbered top level item' do
          expect(lint("1. one\n")).to eq(['1 bullet 1. must be -'])
        end

        it 'skips nested items and fenced code' do
          expect(lint("- one\n  * two\n```\n* three\n```\n")).to eq([])
        end

        it 'flags a dead relative link' do
          expect(lint("[a](nope.md)\n")).to eq(dead)
        end

        it 'gives no finding for a link to a file that is there' do
          expect(lint("[a](here.md)\n")).to eq([])
        end

        it 'sorts the findings by line' do
          expect(lint("[a](nope.md)\n* one\n")).to eq(want)
        end

        it 'flags a size over the limit at line 201' do
          expect(lint("x\n" * 201)).to eq(['201 size 201 > 200, cut 1'])
        end

        it 'gives no size finding at 200' do
          expect(lint("x\n" * 200)).to eq([])
        end

        let(:front) { "---\n---\n#{"x\n" * 199}" }

        it 'counts the lines of a front pair in the size' do
          expect(lint(front)).to eq(['201 size 201 > 200, cut 1'])
        end

        it 'reads a front pair in full' do
          expect(lint("---\n* one\n---\n")).to eq(['2 bullet * must be -'])
        end

        context 'with an unreadable file' do
          let(:readable) { false }

          it 'gives no finding' do
            expect(lint("* one\n")).to eq([])
          end
        end
      end
    end
  end
end
