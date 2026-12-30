require 'rubocop'
require 'rubocop/rspec/support'
require_relative '../../../checks/folder/file_prefix'

module RuboCop
  module Cop
    module Eli
      describe FilePrefix do
        include Spots

        let(:cop_config) { { 'Roots' => %w[lib spec], 'Max' => 2 } }
        let(:config) do
          Config.new({ 'Eli/FilePrefix' => cop_config }, '.rubocop.yml')
        end
        let(:cop) { described_class.new(config) }
        let(:lib) { [] }
        let(:spec) { [] }

        before do
          stub(Dir).glob('**/*.rb', base: './lib') { lib }
          stub(Dir).glob('**/*.rb', base: './spec') { spec }
        end

        def offenses
          inspect_source('x = 1').map(&:message)
        end

        def checksum
          described_class.new(config).external_dependency_checksum
        end

        def grow
          stub(Dir).glob('**/*.rb', base: './lib') { lib + ['a/fork_z.rb'] }
        end

        def line(folder, word, count)
          "#{folder}/#{word}_*: #{count} files, make a folder #{word}"
        end

        def pair
          [line('lib/a', 'fork', 3), line('lib/a', 'cut', 3)].join("\n")
        end

        context 'with 3 files of one prefix' do
          let(:lib) { %w[a/fork_a.rb a/fork_b.rb a/fork_c.rb] }

          it 'flags the prefix' do
            expect(offenses).to eq([line('lib/a', 'fork', 3)])
          end

          {
            'holds the place of the file' => ["# a\nx = 1", [[1, 0, 3]]]
          }.each do |name, (source, spot)|
            it(name) { expect(spots(source)).to eq(spot) }
          end
        end

        context 'with 2 files of one prefix' do
          let(:lib) { %w[a/fork_a.rb a/fork_b.rb] }

          it 'accepts them' do
            expect(offenses).to eq([])
          end
        end

        context 'with a _spec file in the 3' do
          let(:lib) { %w[a/fork_a.rb a/fork_b_spec.rb a/fork_c.rb] }

          it 'counts it by its name without _spec' do
            expect(offenses).to eq([line('lib/a', 'fork', 3)])
          end
        end

        context 'with row_spec, rows_spec and row_bullet_spec' do
          let(:lib) { %w[a/row_spec.rb a/rows_spec.rb a/row_bullet_spec.rb] }

          it 'accepts them' do
            expect(offenses).to eq([])
          end
        end

        context 'with a name that has no _' do
          let(:lib) { %w[a/row.rb a/row_spec.rb a/row_a.rb] }

          it 'does not count it' do
            expect(offenses).to eq([])
          end
        end

        context 'with a bare _spec name' do
          let(:lib) { %w[a/row_spec.rb a/row_a.rb a/row_b.rb] }

          it 'does not count it' do
            expect(offenses).to eq([])
          end
        end

        context 'with the same prefix in two folders' do
          let(:lib) { %w[a/fork_a.rb a/fork_b.rb b/fork_c.rb b/fork_d.rb] }

          it 'accepts them' do
            expect(offenses).to eq([])
          end
        end

        context 'with two prefixes in one folder' do
          let(:lib) do
            %w[
              a/fork_a.rb a/fork_b.rb a/fork_c.rb
              a/cut_a.rb a/cut_b.rb a/cut_c.rb
            ]
          end

          it 'names each prefix on its own line' do
            expect(offenses).to eq([pair])
          end
        end

        it 'globs only ruby files' do
          expect(offenses).to eq([])
        end

        it 'changes the checksum when a file is added' do
          expect { grow }.to change { checksum }
        end

        context 'with no Roots' do
          let(:cop_config) { { 'Max' => 2 } }
          let(:lib) { %w[a/fork_a.rb a/fork_b.rb a/fork_c.rb] }

          it 'accepts 3 files with one prefix' do
            expect(offenses).to eq([])
          end
        end
      end
    end
  end
end
