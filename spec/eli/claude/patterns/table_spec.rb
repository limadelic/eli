require_relative '../../../spec_helper'

module Eli
  module Claude
    module Patterns
      RSpec.describe Table do
        subject(:rows) { described_class.of(word, names) }
        subject(:known) { described_class.known?(word, names) }

        let(:names) { {} }

        context 'with solo' do
          let(:word) { 'solo' }
          let(:want) do
            [
              [:claude, 'CLAUDE.md'],
              [:skill, '.claude/skills/{name}/SKILL.md'],
              [:agent, '.claude/agents/{name}.md']
            ]
          end

          it('lists the rows in pattern order') { expect(rows).to eq(want) }
          it('knows it as a pattern word') { expect(known).to be(true) }
        end

        context 'with idol' do
          let(:word) { 'idol' }
          let(:want) do
            [[:claude, 'CLAUDE.md'], [:agent, '.claude/agents/{name}.md']]
          end

          it('lists the rows in pattern order') { expect(rows).to eq(want) }
          it('knows it as a pattern word') { expect(known).to be(true) }
        end

        context 'with fork' do
          let(:word) { 'fork' }
          let(:want) { [[:local, 'CLAUDE.local.{name}.md']] }

          it('lists the local row') { expect(rows).to eq(want) }
          it('knows it as a pattern word') { expect(known).to be(true) }

          context 'with a config for fork' do
            let(:names) { { 'fork' => { 'local' => 'L-{name}.md' } } }
            let(:want) { [[:local, 'L-{name}.md']] }

            it('gives its local over the built-in one') do
              expect(rows).to eq(want)
            end
          end
        end

        context 'with moon' do
          let(:word) { 'moon' }

          it('does not know it as a pattern word') do
            expect(known).to be(false)
          end
        end

        context 'with a config word' do
          let(:word) { 'duo' }
          let(:names) { { 'duo' => {} } }

          it('knows it as a pattern word') { expect(known).to be(true) }
        end

        context 'with the rows of a config word' do
          let(:word) { 'duo' }
          let(:names) do
            { 'duo' => { 'claude' => 'CLAUDE.md', 'agent' => 'a/{name}.md' } }
          end
          let(:want) { [[:claude, 'CLAUDE.md'], [:agent, 'a/{name}.md']] }

          it('gives the rows in config order') { expect(rows).to eq(want) }
        end

        context 'with a config for solo' do
          let(:word) { 'solo' }
          let(:names) { { 'solo' => { 'claude' => 'NOTES.md' } } }
          let(:want) { [[:claude, 'NOTES.md']] }

          it('gives its rows over the built-in ones') do
            expect(rows).to eq(want)
          end
        end
      end
    end
  end
end
