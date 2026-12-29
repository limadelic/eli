require_relative '../../../spec_helper'

module Eli
  module Kinds
    module Claude
      RSpec.describe Files do
        subject(:files) { described_class.new(argv) }

        let(:argv) { ['CLAUDE.md'] }
        let(:disk) { {} }
        let(:kinds) { [] }
        let(:walked) { {} }
        let(:walk) { Object.new }
        let(:list) { files.list }

        before do
          stub(described_class::Disk).directory? { |path| disk[path] == :dir }
          stub(described_class::Disk).file? { |path| disk[path] == :file }
          stub(described_class::Disk).exist? { |path| disk.key?(path) }
          stub(Kind).of { |x| :claude if kinds.include?(x) }
          stub(Walk).new { walk }
          stub(walk).targets { |args| walked.fetch(args) }
        end

        context 'with no args' do
          let(:argv) { [] }

          it('gives nil') { expect(list).to be_nil }
        end

        context 'with a CLAUDE.md file' do
          let(:disk) { { 'CLAUDE.md' => :file } }
          let(:kinds) { ['CLAUDE.md'] }

          it('takes it') { expect(list).to eq(['CLAUDE.md']) }
          it('is ruled') { expect(files.ruled?).to eq(true) }
        end

        context 'with a CLAUDE.md that is missing' do
          it('takes it as missing') { expect(list).to eq(['CLAUDE.md']) }
        end

        context 'with a folder that holds only CLAUDE.md files' do
          let(:argv) { ['moon'] }
          let(:disk) { { 'moon' => :dir } }
          let(:walked) { { ['moon'] => ['moon/CLAUDE.md'] } }
          let(:kinds) { ['moon/CLAUDE.md'] }

          it('takes its CLAUDE.md') { expect(list).to eq(['moon/CLAUDE.md']) }
        end

        context 'with a folder that holds a skill' do
          let(:argv) { ['mars'] }
          let(:disk) { { 'mars' => :dir } }
          let(:walked) { { ['mars'] => ['mars/SKILL.md'] } }
          let(:kinds) { ['mars/SKILL.md'] }

          it('takes the skill') { expect(list).to eq(['mars/SKILL.md']) }
        end

        context 'with a folder given by its path' do
          let(:argv) { ['sol'] }
          let(:disk) { { 'sol' => :dir } }
          let(:walked) { { ['sol'] => ['sol/SKILL.md'] } }
          let(:kinds) { ['sol/SKILL.md'] }

          it('keeps the path as given') { expect(list).to eq(['sol/SKILL.md']) }
        end

        context 'with a skill and a CLAUDE.md as two args' do
          let(:argv) { ['SKILL.md', 'CLAUDE.md'] }
          let(:disk) { { 'SKILL.md' => :file, 'CLAUDE.md' => :file } }
          let(:kinds) { ['SKILL.md', 'CLAUDE.md'] }

          it('takes both in order') { expect(list).to eq(argv) }
        end

        context 'with an agent file given by its path' do
          let(:argv) { ['agents/mars.md'] }
          let(:disk) { { 'agents/mars.md' => :file } }
          let(:kinds) { ['agents/mars.md'] }

          it('takes it') { expect(list).to eq(['agents/mars.md']) }
        end

        context 'with an agents folder and other md files' do
          let(:argv) { ['.'] }
          let(:disk) { { '.' => :dir } }
          let(:walked) { { ['.'] => ['agents/mars.md', 'notes/x.md'] } }
          let(:kinds) { ['agents/mars.md'] }

          it('takes only the agent') { expect(list).to eq(['agents/mars.md']) }
        end

        context 'with an unreadable folder in a folder' do
          let(:argv) { ['agents'] }
          let(:disk) { { 'agents' => :dir, 'agents/locked' => :dir } }
          let(:walked) { { ['agents'] => ['agents/locked'] } }

          it 'takes it so it is reported' do
            expect(list).to eq(['agents/locked'])
          end
        end

        context 'with a missing path with a slash' do
          let(:argv) { ['moon/mars'] }

          it('takes it as missing') { expect(list).to eq(['moon/mars']) }
        end

        context 'with an arg that is not there' do
          let(:argv) { ['notes.txt'] }

          it('gives nil') { expect(list).to be_nil }
          it('is not ruled') { expect(files.ruled?).to eq(false) }
          it('is unrun') { expect(files.unrun).to eq(['notes.txt']) }
        end

        context 'with an arg that is not there beside a kind' do
          let(:argv) { ['CLAUDE.md', 'notes.txt'] }
          let(:disk) { { 'CLAUDE.md' => :file } }
          let(:kinds) { ['CLAUDE.md'] }

          it('is unrun') { expect(files.unrun).to eq(['notes.txt']) }
        end

        context 'with a md file that is no kind' do
          let(:argv) { ['notes.md'] }
          let(:disk) { { 'notes.md' => :file } }

          it('gives nothing') { expect(list).to eq([]) }
          it('is unrun') { expect(files.unrun).to eq(['notes.md']) }
        end

        context 'with a md file that is no kind beside a kind' do
          let(:argv) { ['CLAUDE.md', 'notes.md'] }
          let(:disk) { { 'CLAUDE.md' => :file, 'notes.md' => :file } }
          let(:kinds) { ['CLAUDE.md'] }

          it('is not unrun') { expect(files.unrun).to eq([]) }
        end

        context 'with a md file that is no kind before a kind' do
          let(:argv) { ['notes.md', 'CLAUDE.md'] }
          let(:disk) { { 'notes.md' => :file, 'CLAUDE.md' => :file } }
          let(:kinds) { ['CLAUDE.md'] }

          it('is not unrun') { expect(files.unrun).to eq([]) }
          it('is ruled') { expect(files.ruled?).to eq(true) }
          it('lists only the kind') { expect(list).to eq(['CLAUDE.md']) }
        end

        context 'with a md file that is no kind beside a folder with no kind' do
          let(:argv) { ['notes.md', 'mars'] }
          let(:disk) { { 'notes.md' => :file, 'mars' => :dir } }
          let(:walked) { { ['mars'] => [] } }

          it('is not unrun') { expect(files.unrun).to eq([]) }
          it('is ruled') { expect(files.ruled?).to eq(true) }
          it('lists nothing') { expect(list).to eq([]) }
        end

        context 'with a folder named CLAUDE.md' do
          let(:argv) { ['CLAUDE.md'] }
          let(:disk) { { 'CLAUDE.md' => :dir } }
          let(:inside) { [] }
          let(:walked) { { ['CLAUDE.md'] => inside } }
          let(:kinds) { inside }

          it('takes nothing from an empty one') { expect(list).to eq([]) }
          it('is ruled') { expect(files.ruled?).to eq(true) }

          context 'with a CLAUDE.md inside it' do
            let(:inside) { ['CLAUDE.md/CLAUDE.md'] }

            it('takes the CLAUDE.md inside it') { expect(list).to eq(inside) }
          end
        end
      end
    end
  end
end
