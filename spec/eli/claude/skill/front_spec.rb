require_relative '../../../spec_helper'

module Eli
  module Claude
    module Skill
      RSpec.describe Front do
        subject(:front) { described_class.new(text, template, check) }

        let(:text) { "---\nname: mars\ndescription: Fixture.\n---\n" }
        let(:body) { "name: mars\ndescription: Fixture." }
        let(:broken) { false }
        let(:fault) { nil }
        let(:tagged) { false }
        let(:tags) { [] }
        let(:name_found) { [] }
        let(:desc_found) { [] }
        let(:names) { [] }
        let(:doc) { Object.new }
        let(:template) { Object.new }
        let(:check) { Object.new }
        let(:name_field) { Object.new }
        let(:desc_field) { Object.new }
        let(:lines) do
          front.findings.map { |found| [found.line, found.text] }
        end

        def finding(line, text) = Output::Finding.new(line, nil, text)

        def tag(line, name)
          [line, "frontmatter has a tag #{name}, eli takes no tags"]
        end

        before do
          mock(Doc).new(body) { doc }
          stub(doc).broken? { broken }
          stub(doc).tagged? { tagged }
          stub(doc).tags { tags }
          stub(template).value('frontmatter', 'name') { 256 }
          stub(template).value('frontmatter', 'description') { 1024 }
          stub(Field).new(doc, 'name', 256) { name_field }
          stub(Field).new(doc, 'description', 1024) { desc_field }
          stub(name_field).findings { name_found }
          stub(desc_field).findings { desc_found }
          stub(check).call(doc) { names }
          stub(doc).broken { fault }
        end

        context 'with a document that does not parse' do
          let(:broken) { true }
          let(:fault) { Object.new }
          let(:fault_line) { 2 }
          let(:problem) { 'mapping values are not allowed in this context' }
          let(:report) { "frontmatter does not parse: #{problem}" }

          before do
            stub(fault).line { fault_line }
            stub(fault).message { problem }
          end

          it 'reports the line of the fault with the parser problem' do
            expect(lines).to eq([[3, report]])
          end

          context 'with a fault that has no line' do
            let(:fault_line) { nil }

            it 'reports it at line 1' do
              expect(lines).to eq([[1, report]])
            end
          end
        end

        context 'with tags' do
          let(:tagged) { true }
          let(:tags) { [[2, '!!str'], [3, '!!float']] }

          it 'reports each tag in the order of the file' do
            expect(lines).to eq([tag(2, '!!str'), tag(3, '!!float')])
          end
        end

        context 'with a tag and a name check' do
          let(:tagged) { true }
          let(:tags) { [[3, '!!float']] }

          it 'reports the tag and no other finding' do
            expect(lines).to eq([tag(3, '!!float')])
          end
        end

        [
          ['no closing dashes', "---\nname: mars\n", ''],
          ['a blank line before the key', "---\n\nname: mars\n", ''],
          ['windows line ends', "---\r\nname: mars\r\n", ''],
          ['a byte order mark', "\uFEFF---\nname: mars\n", '']
        ].each do |title, source, content|
          context "with a front matter that is not closed, #{title}" do
            let(:text) { source }
            let(:body) { content }

            it 'reports no closing dashes' do
              expect(lines).to eq([[1, 'frontmatter has no closing "---"']])
            end
          end
        end

        [
          ['no front matter', "# Mars\n", ''],
          ['no key below the dashes', "---\nMars text\n", ''],
          ['text below the dashes after a blank', "---\n\n# Mars\n", '']
        ].each do |title, source, content|
          context "with #{title}" do
            let(:text) { source }
            let(:body) { content }
            let(:name_found) { [finding(1, 'name missing')] }
            let(:desc_found) { [finding(1, 'description missing')] }
            let(:missing) do
              [[1, 'description missing'], [1, 'name missing']]
            end

            it 'gives the missing fields by id' do
              expect(lines).to eq(missing)
            end
          end
        end

        context 'with a field finding and name findings' do
          let(:name_found) { [finding(3, 'name 257 > 256')] }
          let(:desc_found) { [finding(2, 'description missing')] }
          let(:names) { [finding(3, 'name mars:sol has a colon')] }
          let(:sorted) do
            [
              [2, 'description missing'],
              [3, 'name 257 > 256'],
              [3, 'name mars:sol has a colon']
            ]
          end

          it 'sorts by line, then id, then order' do
            expect(lines).to eq(sorted)
          end
        end

        context 'with the name findings of an agent' do
          let(:names) { [finding(2, 'name mars:sol has a colon')] }

          it 'takes the name findings of the check' do
            expect(lines).to eq([[2, 'name mars:sol has a colon']])
          end
        end

        context 'with the name findings of a skill' do
          let(:names) { [finding(2, 'name pluto is not its folder wide')] }

          it 'takes the name findings of the check' do
            expect(lines).to eq([[2, 'name pluto is not its folder wide']])
          end
        end

        context 'with a check that finds no names' do
          let(:names) { [] }

          it 'takes no name findings' do
            expect(lines).to eq([])
          end
        end

        context 'with a windows line end and a byte order mark' do
          let(:text) do
            "\uFEFF---\r\nname: mars\r\n" \
              "description: Fixture.\r\n---\r\n"
          end

          it 'reads the body as lf text' do
            expect(lines).to eq([])
          end
        end

        context 'with a body after the front matter' do
          let(:text) do
            "---\nname: mars\ndescription: Fixture.\n---\n# Mars\n"
          end

          it 'reads only the front matter' do
            expect(lines).to eq([])
          end
        end

        context 'with a byte order mark and no description' do
          let(:text) { "\uFEFF---\nname: sun\n---\n" }
          let(:body) { 'name: sun' }
          let(:desc_found) { [finding(1, 'description missing')] }

          it 'reports the missing description' do
            expect(lines).to eq([[1, 'description missing']])
          end
        end

        context 'with the limits of the template' do
          it 'takes each limit for its field' do
            expect(lines).to eq([])
          end
        end
      end
    end
  end
end
