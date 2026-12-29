require_relative '../../../spec_helper'

module Eli
  module Claude
    module Patterns
      RSpec.describe Index do
        cases = {
          'reads the rows under the locals section only' => [
            [
              [nil, '## Locals'], ['## Locals', '- nova: /a/nova.md'],
              [nil, '## Rules'], ['## Rules', '- moon: /b.md']
            ],
            [%w[nova /a/nova.md]]
          ],
          'gives no names for an index with no locals section' => [
            [[nil, '# Top'], [nil, '## Rules'], ['## Rules', '- moon: /b.md']],
            []
          ],
          'takes the first row of a name' => [
            [['## Locals', '- nova: /a.md'], ['## Locals', '- nova: /b.md']],
            [%w[nova /a.md]]
          ],
          'leaves a row whose name has a space' => [
            [['## Locals', '- nova sol: /a.md']],
            []
          ],
          'leaves a row with no path' => [
            [['## Locals', '- nova:']],
            []
          ],
          'leaves a row with a blank path' => [
            [['## Locals', '- nova: ']],
            []
          ],
          'leaves a row with text before the dash' => [
            [['## Locals', 'x - nova: /a.md']],
            []
          ],
          'leaves a row with a second line' => [
            [['## Locals', "- nova: /a.md\nx"]],
            []
          ],
          'keeps a path with a space and a colon' => [
            [['## Locals', '- nova: /a b: c.md']],
            [['nova', '/a b: c.md']]
          ]
        }.freeze

        before do
          files = {
            '/moon' => [true, true],
            '/sun' => [true, false],
            '/mars' => [false, false],
            '/ghost' => [false, true]
          }
          files.each do |dir, (there, open)|
            file("#{dir}/CLAUDE.local.md", there, open)
          end
          stub(described_class::Utf8).read('/moon/CLAUDE.local.md') do
            'moon text'
          end
          dont_allow(described_class::Utf8).read('/sun/CLAUDE.local.md')
          dont_allow(described_class::Utf8).read('/mars/CLAUDE.local.md')
          dont_allow(described_class::Utf8).read('/ghost/CLAUDE.local.md')
          listed('', [])
        end

        def file(path, there, open)
          stub(described_class::Disk).file?(path) { there }
          stub(described_class::Disk).readable?(path) { open }
        end

        def listed(text, rows)
          list = Object.new
          stub(list).to_a { rows.map { |owner, line| row(owner, line) } }
          stub(Kinds::Local::Rows).new(text) { list }
        end

        def row(owner, text)
          item = Object.new
          stub(item).owner { owner }
          stub(item).text { text }
          item
        end

        def index(dir = '/moon', rows = [])
          listed('moon text', rows)
          at(dir)
        end

        def at(dir)
          described_class.new("#{dir}/CLAUDE.local.md")
        end

        def named(*texts)
          index('/moon', texts.map { |text| ['## Locals', text] })
        end

        cases.each do |title, (rows, pairs)|
          it(title) { expect(index('/moon', rows).pairs).to eq(pairs) }
        end

        def two = named('- nova: /a.md', '- moon: /b.md')

        it 'gives the path of a name' do
          expect(two.path('moon')).to eq('/b.md')
        end

        it 'gives no path for a name that is not there' do
          expect(named('- moon: /b.md').path('sun')).to be_nil
        end

        it 'gives the names of two rows' do
          expect(two.names).to eq(%w[nova moon])
        end

        it 'gives the file it reads' do
          expect(at('/moon').file).to eq('/moon/CLAUDE.local.md')
        end

        it 'an index that is readable is not unread' do
          expect(at('/moon').unread?).to eq(false)
        end

        it 'an index that is not readable is unread' do
          expect(at('/sun').unread?).to eq(true)
        end

        it 'an index that is not there is not unread' do
          expect(at('/mars').unread?).to eq(false)
        end

        it 'an index that is not readable gives no pairs' do
          expect(at('/sun').pairs).to eq([])
        end

        it 'an index that is not there gives no pairs' do
          expect(at('/mars').pairs).to eq([])
        end

        it 'an index that is not there gives no pairs even if readable' do
          expect(at('/ghost').pairs).to eq([])
        end
      end
    end
  end
end
