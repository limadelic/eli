module Eli
  module Config
    RSpec.describe Sections do
      let(:config) { Object.new }

      describe '.local' do
        subject(:sections) { described_class.local }

        it 'gives the names of the local template' do
          expect(sections.names).to eq(%w[Locals Riley Todo Plans Cards Rules])
        end

        it('is closed') { expect(sections.open?).to be(false) }
      end

      describe '.global' do
        subject(:sections) { described_class.global }

        before do
          stub(Disk).home { '/mars' }
          stub(Disk).cwd { '/mars' }
          stub(Values).new('/mars/.claude', '/mars', '/mars') { config }
          stub(config).section('global') { user }
          stub(config).label { '.eli.yml' }
        end

        context 'with no .eli.yml' do
          let(:user) { {} }

          it 'gives the names of the global template' do
            expect(sections.names).to eq(%w[Shortcuts])
          end

          it('is open') { expect(sections.open?).to be(true) }
        end

        context 'with an own region' do
          let(:user) { { 'regions' => { 'Mars' => {} } } }

          it 'gives the own region' do
            expect(sections.names).to eq(%w[Mars])
          end

          it('is closed') { expect(sections.open?).to be(false) }
        end

        context 'with a heading outside the names' do
          let(:user) { { 'regions' => { 'Mars' => {} } } }

          it('leaves the heading out of the names') do
            expect(sections.names).not_to include('Moon')
          end
        end
      end
    end
  end
end
