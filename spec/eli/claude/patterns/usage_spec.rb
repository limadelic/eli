require_relative '../../../spec_helper'

module Eli
  module Claude
    module Patterns
      RSpec.describe Usage do
        subject(:lines) { described_class.new('solo', folders, disk).lines }

        let(:disk) { Object.new }
        let(:folders) { %w[moon] }
        let(:dirs) { %w[moon] }
        let(:want) { [] }

        before do
          folders.each do |folder|
            stub(disk).directory?(folder) { dirs.include?(folder) }
          end
        end

        context 'with no folder' do
          let(:folders) { [] }
          let(:want) { ['usage: solo needs a folder'] }

          it('names a pattern with no folder') { expect(lines).to eq(want) }
        end

        it('gives no line for a folder that is there') do
          expect(lines).to eq(want)
        end

        context 'with a file typed in place of a folder' do
          let(:folders) { %w[plain.md] }
          let(:want) { ['usage: plain.md is not a folder'] }

          it('names a file typed in place of a folder') do
            expect(lines).to eq(want)
          end
        end

        context 'with a folder that does not exist' do
          let(:folders) { %w[nope] }
          let(:want) { ['usage: nope is not a folder'] }

          it('names a folder that does not exist') { expect(lines).to eq(want) }
        end

        context 'with each wrong folder' do
          let(:folders) { %w[nope moon plain.md] }
          let(:want) do
            ['usage: nope is not a folder', 'usage: plain.md is not a folder']
          end

          it('names each wrong folder in order') { expect(lines).to eq(want) }
        end

        context 'with the root folder' do
          let(:folders) { %w[/] }
          let(:dirs) { %w[/] }
          let(:want) { ['usage: solo needs a named folder'] }

          it('names the root folder as not named') { expect(lines).to eq(want) }
        end

        context 'with a wrong folder and the root folder' do
          let(:folders) { %w[nope /] }
          let(:dirs) { %w[/] }
          let(:want) { ['usage: nope is not a folder'] }

          it('names only the wrong folder') { expect(lines).to eq(want) }
        end

        context 'with a folder name with a NUL byte' do
          let(:folders) { ["mo\0on"] }
          let(:dirs) { [] }
          let(:want) { ["usage: mo\0on is not a folder"] }

          it('names a folder with a NUL byte') { expect(lines).to eq(want) }
        end
      end
    end
  end
end
