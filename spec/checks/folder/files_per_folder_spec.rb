require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../../../checks/folder/files_per_folder'

module RuboCop
  module Cop
    module Eli
      describe FilesPerFolder do
        include Spots

        let(:cop_config) do
          { 'Roots' => %w[lib spec features checks], 'Max' => 15 }
        end
        let(:config) do
          Config.new({ 'Eli/FilesPerFolder' => cop_config }, '.rubocop.yml')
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

        def most(folder, files, subs = 0)
          "#{folder} has #{files} files and #{subs} folders, 15 is the most"
        end

        def checksum
          described_class.new(config).external_dependency_checksum
        end

        def grow
          stub(Dir).glob('**/*', base: './lib') { entries(lib + ['a/new.rb']) }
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

        context 'with 15 files in lib/a' do
          let(:lib) { files('a', 15) }

          it 'accepts it' do
            expect(offenses).to eq([])
          end
        end

        context 'with 16 files in lib/a' do
          let(:lib) { files('a', 16) }

          it 'flags it' do
            expect(offenses).to eq([most('lib/a', 16)])
          end

          {
            'holds the place of the file' => ["# a\nx = 1", [[1, 0, 3]]]
          }.each do |name, (source, spot)|
            it(name) { expect(spots(source)).to eq(spot) }
          end
        end

        context 'with 16 md files in lib/mars' do
          let(:lib) { files('mars', 16, '.md') }

          it 'flags it' do
            expect(offenses).to eq([most('lib/mars', 16)])
          end
        end

        context 'with 16 files in lib/a and 17 in lib/b' do
          let(:lib) { files('a', 16) + files('b', 17) }
          let(:want) { [most('lib/a', 16), most('lib/b', 17)].join("\n") }

          it 'names each bad folder on its own line' do
            expect(offenses).to eq([want])
          end
        end

        context 'with 15 files and a subfolder' do
          let(:lib) { files('a', 15) + files('a/b', 3) }
          let(:want) { ['lib/a has 15 files and 1 folder, 15 is the most'] }

          it 'counts the subfolder as one entry' do
            expect(offenses).to eq(want)
          end
        end

        context 'with 15 files and an empty folder' do
          let(:lib) { files('a', 15) + ['a/d/'] }

          it 'does not count the empty folder' do
            expect(offenses).to eq([])
          end
        end

        context 'with 15 files and a folder of only a folder with a file' do
          let(:lib) { files('a', 15) + files('a/d/e', 1) }
          let(:want) { ['lib/a has 15 files and 1 folder, 15 is the most'] }

          it 'counts the folder' do
            expect(offenses).to eq(want)
          end
        end

        context 'with 10 files and 6 folders in lib/a' do
          let(:lib) { files('a', 10) + subs('a', 6) }

          it 'flags it by the sum of both' do
            expect(offenses).to eq([most('lib/a', 10, 6)])
          end
        end

        context 'with 16 files in the spec root' do
          let(:spec) { files(nil, 16) }

          it 'flags the root' do
            expect(offenses).to eq([most('spec', 16)])
          end
        end

        context 'with 16 files in a fixtures folder' do
          let(:features) { files('support/fixtures/a', 16) }

          it 'flags it, no skip' do
            expect(offenses).to eq([most('features/support/fixtures/a', 16)])
          end
        end

        context 'with 3 files' do
          let(:lib) { files('a', 3) }

          it 'changes the checksum when a file is added' do
            expect { grow }.to change { checksum }
          end
        end

        context 'with no Roots and no Skip' do
          let(:cop_config) { { 'Max' => 15 } }
          let(:lib) { files('a', 16) }

          it 'accepts and raises no error' do
            expect(offenses).to eq([])
          end
        end

        context 'with a skipped folder and 16 files below it' do
          let(:cop_config) do
            { 'Roots' => %w[lib], 'Skip' => ['lib/a'], 'Max' => 15 }
          end
          let(:lib) { files('a', 16) + files('a/b', 16) }

          it 'passes the skipped folder and flags the folder below it' do
            expect(offenses).to eq([most('lib/a/b', 16)])
          end
        end

        context 'with a root that does not exist' do
          let(:cop_config) { { 'Roots' => %w[nowhere], 'Max' => 15 } }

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
