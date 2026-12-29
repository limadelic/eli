require_relative '../../../../spec_helper'

module Eli
  module Kinds
    module Claude
      module Agent
        RSpec.describe SkillName do
          subject(:skill_name) { described_class.new(doc, file) }

          let(:doc) { Object.new }
          let(:file) { 'mars/SKILL.md' }
          let(:value) { 'mars' }
          let(:lines) do
            skill_name.findings.map { |finding| [finding.line, finding.text] }
          end
          let(:outside) { 'has a character other than a-z, 0-9 and dash' }

          before do
            stub(doc).value('name') { value }
            stub(doc).line('name') { 2 }
          end

          context 'with a name that is its folder' do
            it 'accepts it' do
              expect(lines).to eq([])
            end
          end

          context 'with a name that is not its folder' do
            let(:value) { 'pluto' }

            it 'reports the folder it must be' do
              expect(lines).to eq([[2, 'name pluto is not its folder mars']])
            end
          end

          context 'with a capital' do
            let(:value) { 'Mars' }
            let(:file) { 'Mars/SKILL.md' }

            it 'reports the character' do
              expect(lines).to eq([[2, "name Mars #{outside}"]])
            end
          end

          context 'with a space' do
            let(:value) { 'mars sun' }
            let(:file) { 'mars sun/SKILL.md' }

            it 'reports the character' do
              expect(lines).to eq([[2, "name mars sun #{outside}"]])
            end
          end

          context 'with a dot' do
            let(:value) { 'mars.sun' }
            let(:file) { 'mars.sun/SKILL.md' }

            it 'reports the character' do
              expect(lines).to eq([[2, "name mars.sun #{outside}"]])
            end
          end

          context 'with an underscore' do
            let(:value) { 'mars_sun' }
            let(:file) { 'mars_sun/SKILL.md' }

            it 'reports the character' do
              expect(lines).to eq([[2, "name mars_sun #{outside}"]])
            end
          end

          context 'with a dash' do
            let(:value) { 'mars-sun' }
            let(:file) { 'mars-sun/SKILL.md' }

            it 'accepts it' do
              expect(lines).to eq([])
            end
          end

          context 'with a path that has a dot segment' do
            let(:file) { './mars/SKILL.md' }

            it 'reads the folder' do
              expect(lines).to eq([])
            end
          end

          context 'with an absolute path' do
            let(:file) { '/home/moon/mars/SKILL.md' }

            it 'reads the folder' do
              expect(lines).to eq([])
            end
          end

          context 'with no name' do
            let(:value) { '' }

            it 'leaves the missing name to the field' do
              expect(lines).to eq([])
            end
          end
        end
      end
    end
  end
end
