require_relative '../../../spec_helper'

module Eli
  module Config
    module Layers
      RSpec.describe Layer do
        subject(:layer) { described_class.new(path, cwd, home) }

        let(:path) { Pathname(file) }
        let(:file) { '/proj/.eli.yml' }
        let(:cwd) { '/proj' }
        let(:home) { '/home' }
        let(:links) { {} }
        let(:readable) { true }
        let(:text) { '' }
        let(:disk) { { file: true, link: false, exist: true } }
        let(:item) { Pathname('/proj/.eli.yml') }
        let(:present) { described_class.present?(item) }

        before do
          stub(File).binread { text }
          stub(Disk).readable? { readable }
          stub(Disk).real { |part| Pathname(resolve(part.to_s)) }
          stub(Disk).file? { disk[:file] }
          stub(Disk).symlink? { disk[:link] }
          stub(Disk).exist? { disk[:exist] }
        end

        def resolve(name)
          links.inject(name) do |out, (from, to)|
            out.start_with?(from) ? to + out.delete_prefix(from) : out
          end
        end

        def tag(name) = ".eli.yml has a tag #{name}, eli takes no tags"

        shared_examples 'a label' do
          it 'names it' do
            expect(described_class.label(path, cwd, home)).to eq(expected)
          end
        end

        context 'with a linked home' do
          it_behaves_like 'a label'
          let(:file) { '/home/proj/.eli.yml' }
          let(:cwd) { '/link/proj/sub' }
          let(:home) { '/link' }
          let(:links) { { '/link' => '/home' } }
          let(:expected) { '~/proj/.eli.yml' }
        end

        context 'with a path outside home' do
          it_behaves_like 'a label'
          let(:file) { '/outside/.eli.yml' }
          let(:cwd) { '/outside/sub' }
          let(:expected) { '/outside/.eli.yml' }
        end

        context 'with a linked cwd file' do
          it_behaves_like 'a label'
          let(:file) { '/home/proj/.eli.yml' }
          let(:cwd) { '/link/proj' }
          let(:links) { { '/link' => '/home' } }
          let(:expected) { '.eli.yml' }
        end

        context 'with a linked home file' do
          it_behaves_like 'a label'
          let(:file) { '/link/.claude/.eli.yml' }
          let(:links) { { '/link' => '/home' } }
          let(:expected) { '~/.claude/.eli.yml' }
        end

        context 'with a file above cwd under home' do
          it_behaves_like 'a label'
          let(:file) { '/home/proj/.eli.yml' }
          let(:cwd) { '/home/proj/sub' }
          let(:expected) { '~/proj/.eli.yml' }
        end

        context 'with a map' do
          let(:text) { "bullet: '*'\n" }

          it('is ok') { expect(layer).to be_ok }
          it('reads a map') { expect(layer.map).to eq('bullet' => '*') }
        end

        context 'with an empty file' do
          it('is ok') { expect(layer).to be_ok }
          it('has no note') { expect(layer.note).to be_nil }
          it('reads an empty file as an empty map') do
            expect(layer.map).to eq({})
          end
        end

        {
          '.eli.yml is not a map' => {
            'a list' => "- one\n",
            'plain text' => "sol\n"
          },
          '.eli.yml does not parse, repair the yaml' => {
            'a key written two times' => "sections: 2\nsections: 3\n"
          },
          '.eli.yml is not UTF-8, save it as UTF-8' => {
            'a file that is UTF-16' => "\uFEFFa: 1\n".encode('UTF-16LE').b
          },
          '.eli.yml:1 does not parse, repair the yaml' => {
            'a config that does not parse' => "a: [\n",
            'a file that does not parse, tag or not' => "x: !foo [\n"
          },
          '.eli.yml:2 does not parse, repair the yaml' => {
            'a quote never closed on line 2' => "a: 1\nb: \"abc\nc: 3\n"
          },
          '.eli.yml:3 does not parse, repair the yaml' => {
            'a tab as indent on line 3' => "a: 1\nb:\n\tc: 2\n",
            'a CRLF config that ends on line 3' => "a: 1\r\nb: 2\r\nc: [\r\n"
          },
          '.eli.yml:4 does not parse, repair the yaml' => {
            'a too deep indent on line 4' => "a:\n  b: 1\n  c: 2\n      d: 3\n",
            'a too shallow indent on line 4' => "a:\n  b: 1\n  c: 2\n d: 3\n"
          }
        }.each do |note, rows|
          rows.each do |name, input|
            context "with #{name}" do
              let(:text) { input }

              it "says #{note}" do
                expect(layer.note).to eq(note)
              end
            end
          end
        end

        context 'with a yaml date' do
          let(:text) { "step: 2024-01-01\n" }

          it('is ok') { expect(layer).to be_ok }

          it 'reads a yaml date as its text' do
            expect(layer.map).to eq('step' => '2024-01-01')
          end
        end

        context 'with a whole float' do
          let(:text) { "step: 2.0\n" }

          it 'reads 2.0 as the integer 2' do
            expect(layer.map['step']).to eql(2)
          end
        end

        %w[off no yes on].each do |word|
          context "with #{word}" do
            let(:text) { "sections: #{word}\n" }

            it "reads #{word} without quotes as text" do
              expect(layer.map).to eq('sections' => word)
            end
          end
        end

        context 'with branches no and off' do
          let(:text) { "branches: [no, off]\n" }

          it 'reads branches no and off as text' do
            expect(layer.map).to eq('branches' => %w[no off])
          end
        end

        context 'when the file cannot be read' do
          let(:readable) { false }
          let(:unread) { '.eli.yml cannot be read, check its permissions' }

          before do
            mock(Disk).unread('.eli.yml', '/proj/.eli.yml') { unread }
          end

          it 'says it cannot be read' do
            expect(layer.note).to eq(unread)
          end
        end

        context 'when the path is a folder' do
          let(:disk) { { file: false, link: false, exist: true } }
          let(:folder) { '.eli.yml cannot be read, it is a folder' }

          before do
            stub(Disk).directory? { true }
            stub(Disk).unread('.eli.yml', '/proj/.eli.yml') { folder }
          end

          it 'says it is a folder' do
            expect(layer.note).to eq(folder)
          end

          it('is a folder') { expect(layer.folder?).to be(true) }
        end

        context 'when the link is dead' do
          let(:disk) { { file: false, link: true, exist: false } }
          let(:dead) { '.eli.yml cannot be read, its link is dead' }

          before { mock(Disk).unread('.eli.yml', '/proj/.eli.yml') { dead } }

          it 'says its link is dead' do
            expect(layer.note).to eq(dead)
          end
        end

        {
          'a yaml tag' => ["sections: !!binary /w==\n", %w[!!binary]],
          'each tag in the order of the file' => [
            "x: !foo 1\ny: !ruby/object:Object {}\n",
            %w[!foo !ruby/object:Object]
          ],
          'a tag on a top map' => ["!!map\na: 1\n", %w[!!map]],
          'a tag on a key' => ["!foo a: 1\n", %w[!foo]],
          'a tag on a value' => ["b: !!seq [c]\n", %w[!!seq]],
          'a tag on a list item' => ["- !!str c\n", %w[!!str]],
          'a tag and a key written two times' =>
            ["sections: !!binary /w==\nsections: 3\n", %w[!!binary]]
        }.each do |name, (input, names)|
          context "with #{name}" do
            let(:text) { input }

            it 'names each tag as written, with no ruby object made' do
              expect(layer.notes).to eq(names.map { |tagged| tag(tagged) })
            end
          end
        end

        context 'with a bang in quotes or inside a word' do
          let(:text) { "a: '!foo'\nb: x!y\nc: \"!bar\"\n" }

          it('is ok') { expect(layer).to be_ok }

          it 'reads a bang in quotes or inside a word as text' do
            expect(layer.map).to eq('a' => '!foo', 'b' => 'x!y', 'c' => '!bar')
          end
        end

        context 'when the global config cannot be read' do
          let(:file) { '/home/.claude/.eli.yml' }
          let(:readable) { false }
          let(:reason) { 'cannot be read, check its permissions' }

          before do
            mock(Disk).unread('~/.claude/.eli.yml', file) do
              "~/.claude/.eli.yml #{reason}"
            end
          end

          it 'names it by its home path' do
            expect(layer.note).to eq("~/.claude/.eli.yml #{reason}")
          end
        end

        context 'with a pattern entry that is not a map' do
          let(:text) { "patterns:\n  duo: 5\n  trio:\n    claude: X\n" }

          it 'skips a pattern name whose entry is not a map' do
            expect(layer.patterns).to eq('trio' => { 'claude' => 'X' })
          end
        end

        context 'with a patterns block that is not a map' do
          let(:text) { "patterns: 5\n" }

          it 'gives no patterns for a patterns block that is not a map' do
            expect(layer.patterns).to eq({})
          end
        end

        context 'when checking a path' do
          {
            true => {
              'a file' => { file: true, link: false, exist: true },
              'a folder or a pipe' => { file: false, link: false, exist: true },
              'a link to a folder' => { file: false, link: true, exist: true },
              'a link to nothing or to itself' =>
                { file: false, link: true, exist: false }
            },
            false => {
              'no path' => { file: false, link: false, exist: false }
            }
          }.each do |want, rows|
            rows.each do |name, input|
              context "with #{name}" do
                let(:disk) { input }

                it(want ? 'takes it' : 'skips it') do
                  expect(present).to be(want)
                end
              end
            end
          end
        end
      end
    end
  end
end
