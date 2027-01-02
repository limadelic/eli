require_relative '../../../spec_helper'

module Eli
  module Config
    module Layers
      RSpec.describe Stack do
        let(:error) { Output::Error }
        subject(:stack) { described_class.new('/proj/sub', '/home') }

        let(:files) { {} }
        let(:reals) { {} }
        let(:got) { [stack.notes, stack.halted?] }
        let(:near) { '/proj/sub/.eli.yml' }
        let(:far) { '/proj/.eli.yml' }
        let(:skills) { '/home/.claude/skills/.eli.yml' }
        let(:fault) { 'patterns: duo is not a map' }

        before do
          stub(Layer).present? { |path| files.key?(path.to_s) }
          stub(Layer).new { |path| layer(path.to_s) }
          stub(Disk).real do |path|
            reals.fetch(path.to_s, path.to_s)
          end
        end

        def layer(path)
          item = Object.new
          attrs = {
            ok?: true, folder?: false, notes: [], map: {}, patterns: {},
            bad_patterns: []
          }
          attrs.merge(rel: path).merge(files[path])
            .each { |name, value| stub(item).__send__(name) { value } }
          item
        end

        it('has no notes') { expect(got).to eq([[], false]) }

        context 'with only known keys' do
          let(:files) { { near => { map: { 'steps' => 1 } } } }

          it('checks as 0') { expect(stack.check).to eq(0) }
        end

        context 'with an unknown key in a parent folder' do
          let(:files) { { far => { map: { 'foo' => 1 } } } }
          let(:want) { ["#{far} unknown key foo"] }

          it('names it by its path') { expect(stack.notes).to eq(want) }
        end

        context 'with an invalid value' do
          let(:files) { { near => { map: { 'bullet' => 'x' } } } }
          let(:note) { "#{near} bullet: invalid value \"x\"" }

          it('halts and gives its json') { expect(got).to eq([[note], true]) }
          it('raises it') { expect { stack.check }.to raise_error(error, note) }
        end

        context 'with a file that does not parse' do
          let(:note) { "#{near} does not parse" }
          let(:files) { { near => { ok?: false, notes: [note] } } }

          it('raises it') { expect { stack.check }.to raise_error(error, note) }
        end

        context 'with an unknown key to check' do
          let(:files) { { near => { map: { 'moon' => 1 } } } }
          let(:warned) { "#{near} unknown key moon" }

          context 'when warned' do
            before { mock(described_class::Terminal).warn(warned) }

            it('warns it') { stack.check }
          end

          context 'when checked' do
            let(:code) { stack.check }

            before do
              mock(described_class::Terminal).warn(warned)
              code
            end

            it('returns 2 for it') { expect(code).to eq(2) }
          end
        end

        context 'with a cwd layer and a home layer with one key' do
          let(:files) do
            {
              near => { map: { 'steps' => 1, 'moon' => 1 } },
              skills => { map: { 'steps' => 5, 'mars' => 1 } }
            }
          end
          let(:notes) do
            ["#{near} unknown key moon", "#{skills} unknown key mars"]
          end
          let(:want) { [notes, 1] }
          let(:got) { [stack.notes, stack.merged['steps']] }

          it('reads home last, cwd wins') { expect(got).to eq(want) }
        end

        context 'with local limits of two layers in one section' do
          let(:files) do
            {
              skills => {
                map: { 'local' => { 'Rules' => { 'chars' => 40 } } }
              },
              near => { map: { 'local' => { 'Rules' => { 'max' => 20 } } } }
            }
          end
          let(:want) { { 'Rules' => { 'chars' => 40, 'max' => 20 } } }

          it('joins the limits') { expect(stack.merged['local']).to eq(want) }
        end

        context 'with the same local limit in two layers' do
          let(:files) do
            {
              skills => {
                map: { 'local' => { 'Rules' => { 'chars' => 40 } } }
              },
              near => { map: { 'local' => { 'Rules' => { 'chars' => 20 } } } }
            }
          end

          it('nearest wins') do
            expect(stack.merged['local']).to eq('Rules' => { 'chars' => 20 })
          end
        end

        context 'with a parent and a cwd layer' do
          let(:files) do
            {
              far => { map: { 'steps' => 5, 'sections' => 3 } },
              near => { map: { 'steps' => 1 } }
            }
          end
          let(:want) { { 'steps' => 1, 'sections' => 3 } }

          it('merges, nearest wins') { expect(stack.merged).to eq(want) }
        end

        context 'with a config layer three levels above cwd' do
          subject(:stack) { described_class.new('/a/b/c/d', '/home') }

          let(:files) { { '/a/.eli.yml' => { map: { 'steps' => 5 } } } }

          it('reads it') { expect(stack.merged).to eq('steps' => 5) }
        end

        context 'with a folder in the search path and a file above it' do
          let(:files) { { far => { map: { 'branches' => ['moon'] } } } }

          it('reads it') { expect(stack.merged['branches']).to eq(['moon']) }
        end

        context 'with a folder as the cwd layer' do
          let(:note) { "#{near} cannot be read, it is a folder" }
          let(:files) do
            {
              far => { map: { 'steps' => 5 } },
              near => { ok?: false, folder?: true, notes: [note], map: {} }
            }
          end

          it 'names it and does not halt' do
            expect(got).to eq([[note], false])
          end

          it 'reads the layers above it' do
            expect(stack.merged).to eq('steps' => 5)
          end

          it('checks as 2') { expect(stack.check).to eq(2) }
        end

        context 'with a cwd layer that does not parse' do
          let(:note) { "#{near} does not parse" }
          let(:files) do
            {
              far => { map: { 'steps' => 5 } },
              near => { ok?: false, notes: [note], map: { 'moon' => 1 } }
            }
          end

          it('leaves that out') { expect(stack.merged).to eq('steps' => 5) }
          it('gives only its note') { expect(stack.notes).to eq([note]) }
        end

        context 'with two paths to one file' do
          let(:reals) { { skills => far } }
          let(:files) do
            {
              far => { map: { 'moon' => 1 } },
              skills => { map: { 'moon' => 1 } }
            }
          end
          let(:want) { ["#{far} unknown key moon"] }

          it('keeps the first') { expect(stack.notes).to eq(want) }
        end

        context 'with a home layer and a cwd layer' do
          let(:files) do
            {
              skills => { map: { 'steps' => 5 } },
              near => { map: { 'steps' => 1 } }
            }
          end

          it('folder config wins') { expect(stack.merged).to eq('steps' => 1) }
        end

        context 'with a pattern name in two layers' do
          let(:files) do
            {
              skills => { patterns: { 'duo' => { 'claude' => 'CLAUDE.md' } } },
              near => { patterns: { 'duo' => { 'claude' => 'NOTES.md' } } }
            }
          end
          let(:want) { { 'duo' => { 'claude' => 'NOTES.md' } } }

          it('nearest layer wins whole') { expect(stack.patterns).to eq(want) }
        end

        context 'with a different pattern name in each layer' do
          let(:files) do
            {
              skills => { patterns: { 'duo' => { 'claude' => 'CLAUDE.md' } } },
              near => { patterns: { 'trio' => { 'claude' => 'NOTES.md' } } }
            }
          end
          let(:names) { stack.patterns.keys }

          it('keeps every name') do
            expect(names).to contain_exactly('duo', 'trio')
          end
        end

        context 'with a pattern fault' do
          let(:files) { { near => { bad_patterns: [fault] } } }
          let(:want) { [["#{near} #{fault}"], true] }

          it('names it with its path, halts') { expect(got).to eq(want) }
        end

        context 'with value faults and unknown keys' do
          let(:rules) do
            {
              'moon' => 1, 'sections' => 'moon',
              'bullet' => 'mars', 'mars' => 1
            }
          end
          let(:files) { { near => { map: rules } } }
          let(:want) do
            [
              "#{near} sections: invalid value \"moon\"",
              "#{near} bullet: invalid value \"mars\"",
              "#{near} unknown key moon",
              "#{near} unknown key mars"
            ]
          end

          it('lists faults, then rules, in order') do
            expect(stack.notes).to eq(want)
          end
        end

        context 'with unknown keys' do
          let(:files) { { near => { map: { 'moon' => 1, 'mars' => 1 } } } }
          let(:want) do
            ["#{near} unknown key moon", "#{near} unknown key mars"]
          end

          it('lists them in file order') { expect(stack.notes).to eq(want) }
        end

        context 'with a local section that is no map and an unknown one' do
          let(:local) do
            { 'Rules' => 40, 'Moon' => { 'chars' => 4 } }
          end
          let(:files) { { near => { map: { 'local' => local } } } }
          let(:want) do
            [
              "#{near} local.Rules: invalid value 40",
              "#{near} unknown key local.Moon.chars"
            ]
          end

          it('halts and names both') { expect(got).to eq([want, true]) }
        end

        context 'with an unknown limit in local' do
          let(:local) { { 'Rules' => { 'mark' => '*', 'max' => 20 } } }
          let(:files) { { near => { map: { 'local' => local } } } }

          it('keeps only the known limits') do
            expect(stack.local).to eq('Rules' => { 'max' => 20 })
          end
        end

        context 'with unknown keys and a pattern fault' do
          let(:files) do
            { near => { map: { 'moon' => 1 }, bad_patterns: [fault] } }
          end
          let(:want) { ["#{near} unknown key moon", "#{near} #{fault}"] }

          it('lists the fault last') { expect(stack.notes).to eq(want) }
        end
      end
    end
  end
end
