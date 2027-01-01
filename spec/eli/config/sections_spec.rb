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

        it 'gives the bullets of a list section' do
          expect(sections.bullets('Todo')).to include('max' => 10)
        end

        it 'gives the max of the Rules list' do
          expect(sections.bullets('Rules')).to include('max' => 50)
        end

        it 'is nil for a section that is not a list' do
          expect(sections.bullets('Riley')).to be_nil
        end

        it 'is nil for a name the template does not have' do
          expect(sections.bullets('Nope')).to be_nil
        end
      end

      describe '.global' do
        subject(:sections) { described_class.global }

        before do
          stub(Disk).home { '/mars' }
          stub(Disk).cwd { '/mars' }
          stub(Layers::Values).new('/mars/.claude', '/mars', '/mars') { config }
          stub(config).section('global') { user }
          stub(config).label { '.eli.yml' }
        end

        context 'with no .eli.yml' do
          let(:user) { {} }

          it 'gives the names of the global template' do
            expect(sections.names).to eq(%w[Shortcuts])
          end

          it('is open') { expect(sections.open?).to be(true) }

          it 'gives the bullets of a region' do
            expect(sections.bullets('Shortcuts')).to include('max' => 20)
          end

          it 'gives the chars of the whole file to a region' do
            expect(sections.bullets('Shortcuts')).to include('chars' => 255)
          end
        end

        context 'with own bullets in a region' do
          let(:user) do
            { 'regions' => { 'Mars' => { 'bullets' => { 'max' => 3 } } } }
          end

          it 'gives its own max' do
            expect(sections.bullets('Mars')).to include('max' => 3)
          end

          it 'keeps the chars of the whole file' do
            expect(sections.bullets('Mars')).to include('chars' => 255)
          end
        end

        context 'with a region that has only required' do
          let(:user) { { 'regions' => { 'Mars' => { 'required' => true } } } }

          it 'is nil' do
            expect(sections.bullets('Mars')).to be_nil
          end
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
