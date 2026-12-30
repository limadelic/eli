require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../../../checks/folder/folders_per_folder'

module RuboCop
  module Cop
    module Eli
      describe FoldersPerFolder do
        include Spots

        let(:cop_config) do
          { 'Roots' => %w[lib spec features checks], 'Max' => 7 }
        end
        let(:config) do
          Config.new({ 'Eli/FoldersPerFolder' => cop_config }, '.rubocop.yml')
        end
        let(:cop) { described_class.new(config) }
        let(:lib) { [] }
        let(:spec) { [] }
        let(:features) { [] }
        let(:checks) { [] }

        before do
          %w[lib spec features checks].each do |root|
            stub(Dir).glob('**/*', base: "./#{root}") { entries(send(root)) }
            stub(Dir).glob('**/*/', base: "./#{root}") { folders(send(root)) }
          end
        end

        def offenses
          inspect_source('x = 1').map(&:message)
        end

        def files(folder, count, ext = '.rb')
          Array.new(count) { |i| [folder, "f#{i}#{ext}"].compact.join('/') }
        end

        def subs(folder, count)
          (0...count).flat_map { |i| files("#{folder}/d#{i}", 1) }
        end

        def entries(paths)
          (paths.map { |path| path.delete_suffix('/') } + dirs(paths)).uniq
        end

        def folders(paths)
          dirs(paths).map { |dir| "#{dir}/" }
        end

        def dirs(paths)
          paths.flat_map { |path| chain(folder_of(path)) }.uniq
        end

        def folder_of(path)
          path.end_with?('/') ? path.delete_suffix('/') : File.dirname(path)
        end

        def chain(dir)
          dir == '.' ? [] : [dir, *chain(File.dirname(dir))]
        end

        context 'with 7 folders in lib/a' do
          let(:lib) { subs('a', 7) }

          it 'accepts it' do
            expect(offenses).to eq([])
          end
        end

        context 'with 7 folders and an empty folder in lib/a' do
          let(:lib) { subs('a', 7) + ['a/d7/'] }

          it 'does not count the empty folder' do
            expect(offenses).to eq([])
          end
        end

        context 'with 7 folders and a folder of only a folder with a file' do
          let(:lib) { subs('a', 7) + files('a/d7/e', 1) }

          it 'counts the folder' do
            expect(offenses).to eq(['lib/a has 8 folders, 7 is the most'])
          end
        end

        context 'with 8 folders in lib/a' do
          let(:lib) { subs('a', 8) }

          it 'flags it' do
            expect(offenses).to eq(['lib/a has 8 folders, 7 is the most'])
          end
        end

        context 'with 8 folders in the spec root' do
          let(:spec) { (0...8).flat_map { |i| files("d#{i}", 1) } }

          it 'flags the root' do
            expect(offenses).to eq(['spec has 8 folders, 7 is the most'])
          end
        end

        context 'with a skipped folder and 8 folders below it' do
          let(:cop_config) do
            { 'Roots' => %w[lib], 'Skip' => ['lib/a'], 'Max' => 7 }
          end
          let(:lib) { subs('a', 8) + subs('a/d0', 8) }

          it 'passes the skipped folder and flags the folder below it' do
            expect(offenses).to eq(['lib/a/d0 has 8 folders, 7 is the most'])
          end
        end

        context 'with a root that does not exist' do
          let(:cop_config) { { 'Roots' => %w[nowhere], 'Max' => 7 } }

          before do
            stub(Dir).glob('**/*', base: './nowhere') { [] }
            stub(Dir).glob('**/*/', base: './nowhere') { [] }
          end

          it 'accepts and raises no error' do
            expect(offenses).to eq([])
          end
        end
      end
    end
  end
end
