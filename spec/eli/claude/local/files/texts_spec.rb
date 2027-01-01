module Eli
  module Claude
    module Local
      module Files
        RSpec.describe Texts do
          let(:bullets) { { 'mark' => '-', 'max' => 10, 'chars' => 200 } }

          context 'with the shipped template' do
            subject(:texts) { described_class.new }

            let(:shipped) do
              {
                '## Locals' => bullets,
                '## Todo' => bullets,
                '## Plans' => bullets,
                '## Cards' => bullets,
                '## Rules' => bullets.merge('max' => 50)
              }
            end
            let(:swears) do
              %w[
                fuck fucking fucked fuckin fucks fuckers motherfucker shit
                shitty bullshit cojones cojonazos pinga pingas repinga puta
                putas mierda mofo mofos sht wtf
              ]
            end
            let(:titles) do
              [
                '## Locals', '## Riley', '## Todo',
                '## Plans', '## Cards', '## Rules'
              ]
            end

            it('accepts the local template') do
              expect { texts }.not_to raise_error
            end
            it('reads the bullets') { expect(texts.bulleted).to eq(shipped) }
            it('reads the words of a key') { expect(texts.words).to eq(3) }
            it('reads the swears') { expect(texts.swears.size).to eq(22) }
            it('names the swears') { expect(texts.swears).to eq(swears) }
            it('titles the sections') { expect(texts.sections).to eq(titles) }
          end

          context 'with a template' do
            let(:template) { Object.new }

            subject(:texts) { described_class.new(template) }

            context 'with bulleted and plain sections' do
              let(:sections) do
                {
                  'Locals' => { 'bullets' => bullets },
                  'Todo' => { 'bullets' => bullets },
                  'Riley' => {}
                }
              end
              let(:want) { { '## Locals' => bullets, '## Todo' => bullets } }
              let(:titles) { ['## Locals', '## Todo', '## Riley'] }

              before { stub(template).value('sections') { sections } }

              it('keeps the bulleted sections') do
                expect(texts.bulleted).to eq(want)
              end
              it('titles the sections') { expect(texts.sections).to eq(titles) }
            end

            context 'with a local limit' do
              subject(:texts) { described_class.new(template, local: local) }

              let(:local) { { 'Todo' => { 'chars' => 40 } } }
              let(:todo) { texts.bulleted['## Todo'] }
              let(:sections) { { 'Todo' => { 'bullets' => bullets } } }

              before { stub(template).value('sections') { sections } }

              it('lowers the chars') { expect(todo['chars']).to eq(40) }
              it('keeps the other limits') { expect(todo['max']).to eq(10) }
            end

            context 'with a hidden section' do
              subject(:texts) do
                described_class.new(template).hiding(['## Locals'])
              end

              let(:sections) do
                {
                  'Locals' => { 'bullets' => bullets },
                  'Todo' => { 'bullets' => bullets }
                }
              end

              before { stub(template).value('sections') { sections } }

              it('drops the hidden section') do
                expect(texts.bulleted.keys).to eq(['## Todo'])
              end
            end

            context 'with a words count' do
              before { stub(template).value('key', 'words') { 2 } }

              it('passes the words of a key') { expect(texts.words).to eq(2) }
            end

            context 'with a swear list' do
              before { stub(template).value('swears') { ['shit'] } }

              it('passes the swears') { expect(texts.swears).to eq(%w[shit]) }
            end
          end

          context 'when built from a stack' do
            subject(:texts) { described_class.for(stack) }

            let(:stack) { Object.new }

            before { stub(stack).local { { 'Todo' => { 'chars' => 40 } } } }

            it('lowers the chars') do
              expect(texts.bulleted['## Todo']['chars']).to eq(40)
            end
          end
        end
      end
    end
  end
end
