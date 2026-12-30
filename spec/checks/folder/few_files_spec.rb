require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../../../checks/folder/few_files'

module RuboCop
  module Cop
    module Eli
      describe FewFiles do
        include Spots

        let(:cop_config) do
          {
            'Roots' => %w[lib spec features checks],
            'Skip' => ['lib', 'features/support/fixtures*'],
            'Min' => 3
          }
        end
        let(:config) do
          Config.new({ 'Eli/FewFiles' => cop_config }, '.rubocop.yml')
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

        def least(folder, count)
          "#{folder} has #{count} files, 3 is the least"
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

        def entries(paths)
          paths + dirs(paths)
        end

        def folders(paths)
          dirs(paths).map { |dir| "#{dir}/" }
        end

        def dirs(paths)
          paths.flat_map { |path| parents(path) }.uniq
        end

        def parents(path)
          dir = File.dirname(path)
          dir == '.' ? [] : [dir, *parents(dir)]
        end

        context 'with 2 files in lib/a' do
          let(:lib) { files('a', 2) }

          it 'flags it' do
            expect(offenses).to eq(['lib/a has 2 files, 3 is the least'])
          end

          {
            'holds the place of the file' => ["# a\nx = 1", [[1, 0, 3]]]
          }.each do |name, (source, spot)|
            it(name) { expect(spots(source)).to eq(spot) }
          end
        end

        context 'with 1 file in lib/a' do
          let(:lib) { files('a', 1) }

          it 'flags it in the singular' do
            expect(offenses).to eq(['lib/a has 1 file, 3 is the least'])
          end
        end

        context 'with 3 files in lib/a' do
          let(:lib) { files('a', 3) }

          it 'accepts it' do
            expect(offenses).to eq([])
          end
        end

        context 'with 2 md files in lib/mars' do
          let(:lib) { files('mars', 2, '.md') }

          it 'flags it' do
            expect(offenses).to eq(['lib/mars has 2 files, 3 is the least'])
          end
        end

        context 'with 3 files of mixed kinds' do
          let(:lib) do
            files('moon', 1) + files('moon', 1, '.md') + files('moon', 1, '.js')
          end

          it 'accepts it' do
            expect(offenses).to eq([])
          end
        end

        context 'with only subfolders' do
          let(:lib) { files('a/b', 3) }

          it 'accepts lib/a with 0 files' do
            expect(offenses).to eq([])
          end
        end

        context 'with 2 files and a subfolder of 3' do
          let(:lib) { files('a', 2) + files('a/b', 3) }

          it 'does not count the subfolder' do
            expect(offenses).to eq(['lib/a has 2 files, 3 is the least'])
          end
        end

        context 'with 2 files in lib/a and 2 in lib/b' do
          let(:lib) { files('a', 2) + files('b', 2) }
          let(:want) { [least('lib/a', 2), least('lib/b', 2)].join("\n") }

          it 'names each bad folder on its own line' do
            expect(offenses).to eq([want])
          end
        end

        context 'with 2 files in the spec root' do
          let(:spec) { files(nil, 2) }

          it 'flags the root' do
            expect(offenses).to eq(['spec has 2 files, 3 is the least'])
          end
        end

        context 'with 2 files in the checks root' do
          let(:checks) { files(nil, 2) }

          it 'flags the root' do
            expect(offenses).to eq(['checks has 2 files, 3 is the least'])
          end
        end

        context 'with 2 files in lib and 2 in lib/a' do
          let(:lib) { files(nil, 2) + files('a', 2) }

          it 'passes lib but checks lib/a' do
            expect(offenses).to eq(['lib/a has 2 files, 3 is the least'])
          end
        end

        context 'with 2 and 1 files in a fixtures folder' do
          let(:features) do
            files('support/fixtures/a', 2) + files('support/fixtures/a/b', 1)
          end

          it 'skips it' do
            expect(offenses).to eq([])
          end
        end

        context 'with 3 files' do
          let(:lib) { files('a', 3) }

          it 'changes the checksum when a file is added' do
            expect { grow }.to change { checksum }
          end
        end

        context 'with no Roots and no Skip' do
          let(:cop_config) { { 'Min' => 3 } }
          let(:lib) { files('a', 2) }

          it 'accepts and raises no error' do
            expect(offenses).to eq([])
          end
        end
      end
    end
  end
end
