module Eli
  module Claude
    module Local
      module Rules
        module Plan
          RSpec.describe Outline do
            subject(:bulleted) { described_class.new('moon.yml').bulleted }

            let(:bullets) { { 'max' => 3, 'chars' => 200 } }

            before do
              mock(described_class::TemplateFile).data('moon.yml') { data }
            end

            context 'with bullets in a section' do
              let(:data) do
                { 'sections' => { 'Mars' => { 'bullets' => bullets } } }
              end
              let(:want) { { '## Mars' => bullets } }

              it('gives the bullets by owner') { expect(bulleted).to eq(want) }
            end

            context 'with a section and no bullets' do
              let(:data) { { 'sections' => { 'Sol' => nil } } }

              it('gives no bullets') { expect(bulleted).to eq({}) }
            end

            context 'with a section that has checkboxes' do
              subject(:boxed) { described_class.new('moon.yml').boxed }

              let(:data) do
                {
                  'sections' => {
                    'Mars' => { 'checkbox' => true }, 'Sol' => nil
                  }
                }
              end

              it('gives the checkbox sections') do
                expect(boxed).to eq(['## Mars'])
              end
            end

            context 'with a line limit' do
              subject(:lines) { described_class.new('moon.yml').lines }

              let(:data) { { 'lines' => 100 } }

              it('gives the lines') { expect(lines).to eq(100) }
            end
          end
        end
      end
    end
  end
end
