require_relative '../../../spec_helper'

module Eli
  module Claude
    module Md
      RSpec.describe Walk do
        subject(:walk) { described_class.new }

        let(:tree) { { '/w' => :dir } }
        let(:links) { {} }
        let(:denied) { [] }
        let(:locked) { [] }
        let(:args) { ['/w'] }
        let(:want) { [] }
        let(:got) { walk.targets(args) }

        before do
          stub(described_class::Disk).exist? do |path|
            %i[file dir pipe].include?(kind(path))
          end
          stub(described_class::Disk).file? { |path| kind(path) == :file }
          stub(described_class::Disk).directory? { |path| kind(path) == :dir }
          stub(described_class::Disk).symlink? { |path| links.key?(path) }
          stub(described_class::Disk).readable? { |p| !denied.include?(p) }
          stub(described_class::Disk).executable? do |path|
            !locked.include?(path)
          end
          stub(described_class::Disk).real { |path| resolve(path) }
          stub(described_class::Disk).children { |path| children(path) }
        end

        def kind(path) = tree[resolve(path)]

        def resolve(path)
          from, to = links.find { |key, _| (path + '/').start_with?("#{key}/") }
          from && from != to ? resolve(path.sub(from, to)) : path
        end

        def children(path)
          dir = resolve(path)
          keys = (tree.keys + links.keys).reject { |key| key == dir }
          keys.filter_map { |k| File.basename(k) if File.dirname(k) == dir }
        end

        context 'with a lintable file and a notes file' do
          let(:tree) do
            super().merge('/w/CLAUDE.local.md' => :file, '/w/notes.md' => :file)
          end
          let(:want) { ['/w/CLAUDE.local.md'] }

          it('keeps only the lintable files of a folder') do
            expect(got).to eq(want)
          end
        end

        context 'with a name that is not UTF-8' do
          let(:tree) { super().merge('/w/CLAUDE.md' => :file) }
          let(:want) { ['/w/CLAUDE.md', "/w/bad\uFFFD.md"] }
          let(:names) { ["bad\uFFFD.md", 'CLAUDE.md'] }

          before { stub(described_class::Disk).children('/w') { names } }

          it('gives the bad name beside the file') { expect(got).to eq(want) }
        end

        context 'with a folder that links back to its parent' do
          let(:links) { { '/w/loop' => '/w' } }

          it('stops at the link') { expect(got).to eq(want) }
        end

        context 'with a file beside a folder that links back' do
          let(:tree) { super().merge('/w/CLAUDE.local.md' => :file) }
          let(:links) { { '/w/loop' => '/w' } }
          let(:want) { ['/w/CLAUDE.local.md'] }

          it('keeps the file beside the link') { expect(got).to eq(want) }
        end

        context 'with a file as an argument' do
          let(:args) { ['notes.md'] }
          let(:want) { ['notes.md'] }

          it('gives a file that is named as an argument') do
            expect(got).to eq(want)
          end
        end

        context 'with the current folder as an argument' do
          let(:tree) { { '.' => :dir, 'CLAUDE.local.md' => :file } }
          let(:args) { ['.'] }
          let(:want) { ['CLAUDE.local.md'] }

          it('gives a path with no ./ at the start') { expect(got).to eq(want) }
        end

        context 'with an absolute folder as an argument' do
          let(:tree) { super().merge('/w/CLAUDE.local.md' => :file) }
          let(:want) { ['/w/CLAUDE.local.md'] }

          it('keeps an absolute folder absolute') { expect(got).to eq(want) }
        end

        context 'with a node_modules folder as an argument' do
          let(:tree) do
            super().merge(
              '/w/node_modules' => :dir, '/w/node_modules/CLAUDE.md' => :file
            )
          end
          let(:args) { ['/w/node_modules'] }
          let(:want) { ['/w/node_modules/CLAUDE.md'] }

          it('walks it') { expect(got).to eq(want) }
        end

        context 'with a file named node_modules' do
          let(:tree) { super().merge('/w/node_modules' => :file) }

          it('gives nothing') { expect(got).to eq([]) }
        end

        context 'with a file named .git' do
          let(:tree) { super().merge('/w/.git' => :file) }

          it('gives nothing') { expect(got).to eq([]) }
        end

        context 'with a path with a NUL as the argument' do
          let(:tree) { super().merge("/w/a\0b" => :file) }
          let(:args) { ["/w/a\0b"] }
          let(:want) { ["/w/a\0b"] }

          it('gives the path as it is') { expect(got).to eq(want) }
        end

        context 'with a folder under node_modules as an argument' do
          let(:tree) do
            super().merge(
              '/w/node_modules' => :dir, '/w/node_modules/x' => :dir,
              '/w/node_modules/x/CLAUDE.md' => :file
            )
          end
          let(:args) { ['/w/node_modules/x'] }
          let(:want) { ['/w/node_modules/x/CLAUDE.md'] }

          it('walks it') { expect(got).to eq(want) }
        end

        context 'with a nested node_modules folder' do
          let(:tree) do
            super().merge(
              '/w/a' => :dir, '/w/a/node_modules' => :dir,
              '/w/a/node_modules/CLAUDE.md' =>
                :file, '/w/CLAUDE.local.md' => :file
            )
          end
          let(:want) { ['/w/CLAUDE.local.md'] }

          it('skips it in a walk') { expect(got).to eq(want) }
        end

        context 'with a nested .trash folder' do
          let(:tree) do
            super().merge(
              '/w/.trash' => :dir, '/w/.trash/CLAUDE.md' => :file,
              '/w/CLAUDE.md' => :file
            )
          end
          let(:want) { ['/w/CLAUDE.md'] }

          it('skips it in a walk') { expect(got).to eq(want) }
        end

        context 'with a backup local only' do
          let(:tree) { super().merge('/w/CLAUDE.local.mars.md.bak' => :file) }

          it('skips it in a walk') { expect(got).to eq(want) }
        end

        context 'with a .claude folder' do
          let(:tree) do
            super().merge('/w/.claude' => :dir, '/w/.claude/CLAUDE.md' => :file)
          end
          let(:want) { ['/w/.claude/CLAUDE.md'] }

          it('walks it in a walk') { expect(got).to eq(want) }
        end

        context 'with a node_modules symlink to a folder' do
          let(:tree) do
            super().merge('/other' => :dir, '/other/CLAUDE.md' => :file)
          end
          let(:links) { { '/w/node_modules' => '/other' } }

          it('skips it in a walk') { expect(got).to eq(want) }
        end

        context 'with a SKILL.md link to a missing file' do
          let(:links) { { '/w/SKILL.md' => '/w/nowhere.md' } }
          let(:want) { ['/w/SKILL.md'] }

          it('gives the link') { expect(got).to eq(want) }
        end

        context 'with two links to missing files in a folder' do
          let(:links) do
            { '/w/SKILL.md' => '/w/a.md', '/w/CLAUDE.md' => '/w/b.md' }
          end
          let(:want) { ['/w/CLAUDE.md', '/w/SKILL.md'] }

          it('gives both links') { expect(got).to eq(want) }
        end

        context 'with a SKILL.md link to itself' do
          let(:links) { { '/w/SKILL.md' => '/w/SKILL.md' } }
          let(:want) { ['/w/SKILL.md'] }

          it('gives the link') { expect(got).to eq(want) }
        end

        context 'with a SKILL.md in a nested folder' do
          let(:tree) do
            super().merge('/w/sub' => :dir, '/w/sub/SKILL.md' => :file)
          end
          let(:want) { ['/w/sub/SKILL.md'] }

          it('walks it') { expect(got).to eq(want) }
        end

        context 'with a folder that is not open' do
          let(:tree) { super().merge('/w/CLAUDE.local.md' => :file) }
          let(:denied) { ['/w'] }
          let(:want) { ['/w'] }

          it('gives the folder as it is') { expect(got).to eq(want) }
        end

        context 'with a folder inside a folder that is not open' do
          let(:tree) do
            super().merge(
              '/w/a' =>
                :dir, '/w/a/CLAUDE.md' => :file, '/w/CLAUDE.local.md' => :file
            )
          end
          let(:denied) { ['/w/a'] }
          let(:want) { ['/w/CLAUDE.local.md', '/w/a'] }

          it('gives it as it is beside the files') { expect(got).to eq(want) }
        end

        context 'with two lintable files out of order' do
          let(:tree) do
            super().merge('/w/SKILL.md' => :file, '/w/CLAUDE.md' => :file)
          end
          let(:want) { ['/w/CLAUDE.md', '/w/SKILL.md'] }

          it('gives them sorted by path') { expect(got).to eq(want) }
        end

        context 'with a pipe named CLAUDE.md' do
          let(:tree) { super().merge('/w/CLAUDE.md' => :pipe) }

          it('skips it in a walk') { expect(got).to eq(want) }
        end

        context 'with a folder linked to a sibling folder' do
          let(:tree) do
            super().merge(
              '/w/moon' => :dir, '/w/moon/CLAUDE.md' => :file,
              '/w/mars' => :dir, '/w/mars/CLAUDE.md' => :file
            )
          end
          let(:links) { { '/w/moon/sol' => '/w/mars' } }
          let(:args) { ['/w/moon'] }
          let(:want) { ['/w/moon/CLAUDE.md', '/w/moon/sol/CLAUDE.md'] }

          it('lists the files inside the linked folder') do
            expect(got).to eq(want)
          end
        end

        context 'with a folder in agents named like an md file' do
          let(:tree) do
            super().merge(
              '/w/agents' => :dir, '/w/agents/pluto.md' => :dir,
              '/w/agents/pluto.md/notes.txt' => :file
            )
          end
          let(:args) { ['/w/agents'] }

          it('skips it in a walk') { expect(got).to eq(want) }
        end

        describe '.present?' do
          let(:got) { described_class.present?(path) }

          context 'with a name that is not UTF-8' do
            let(:path) { "/w/bad\uFFFD.md" }

            it('is present') { expect(got).to be true }
          end

          context 'with a name that is missing' do
            let(:path) { '/w/nope.md' }

            it('is not present') { expect(got).to be false }
          end
        end

        describe '.open?' do
          let(:got) { described_class.open?(path) }
          let(:path) { '/w/f' }
          let(:tree) { { '/w' => :dir, '/w/f' => :file, '/w/d' => :dir } }

          it('opens a readable file') { expect(got).to be true }

          context 'with a file that is not readable' do
            let(:denied) { ['/w/f'] }

            it('does not open it') { expect(got).to be false }
          end

          context 'with a file that is not executable' do
            let(:locked) { ['/w/f'] }

            it('opens it') { expect(got).to be true }
          end

          context 'with a folder' do
            let(:path) { '/w/d' }

            it('opens a readable and executable folder') do
              expect(got).to be true
            end
          end

          context 'with a folder that is not executable' do
            let(:path) { '/w/d' }
            let(:locked) { ['/w/d'] }

            it('does not open it') { expect(got).to be false }
          end
        end
      end
    end
  end
end
