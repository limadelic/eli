require_relative '../../spec_helper'

module Eli
  module Config
    RSpec.describe Word do
      subject(:faults) { described_class.new(name, entry).faults }

      let(:name) { 'duo' }
      let(:entry) { { 'claude' => 'CLAUDE.md' } }
      let(:hint) { 'use agent, claude, local or skill' }
      let(:want) { [] }

      context 'with a file that is not known' do
        let(:entry) { { 'bogus' => 'x' } }
        let(:want) { [%(patterns: duo unknown file "bogus", #{hint})] }

        it('says a file that is not known') { expect(faults).to eq(want) }
      end

      context 'with a path that is not a string' do
        let(:entry) { { 'claude' => 5 } }
        let(:want) { ['patterns: duo.claude is not a path'] }

        it('says a path that is not a string') { expect(faults).to eq(want) }
      end

      context 'with an empty path' do
        let(:entry) { { 'claude' => '' } }
        let(:want) { ['patterns: duo.claude is not a path'] }

        it('says an empty path') { expect(faults).to eq(want) }
      end

      context 'with a path of spaces' do
        let(:entry) { { 'claude' => '   ' } }
        let(:want) { ['patterns: duo.claude is not a path'] }

        it('says a path of spaces') { expect(faults).to eq(want) }
      end

      context 'with a local path with no {name}' do
        let(:entry) { { 'local' => 'NOTES.md' } }
        let(:want) { ['patterns: duo.local must have {name} one time'] }

        it('says a local path with no {name}') { expect(faults).to eq(want) }
      end

      context 'with a local path with {name} two times' do
        let(:entry) { { 'local' => 'a/{name}/{name}.md' } }
        let(:want) { ['patterns: duo.local must have {name} one time'] }

        it 'says a local path with {name} two times' do
          expect(faults).to eq(want)
        end
      end

      context 'with an entry that is not a map' do
        let(:entry) { 5 }
        let(:want) { ['patterns: duo is not a map'] }

        it('says an entry that is not a map') { expect(faults).to eq(want) }
      end

      context 'with a name that is a command word' do
        let(:name) { 'skill' }
        let(:want) { ['patterns: skill is a command word'] }

        it('says a name that is a command word') { expect(faults).to eq(want) }
      end

      context 'with a name that is the global command word' do
        let(:name) { 'global' }
        let(:want) { ['patterns: global is a command word'] }

        it 'says a name that is the global command word' do
          expect(faults).to eq(want)
        end
      end

      context 'with a config fork' do
        let(:name) { 'fork' }
        let(:entry) { { 'local' => 'L-{name}.md' } }

        it 'says nothing for a config fork, fork is a pattern word' do
          expect(faults).to eq(want)
        end
      end

      context 'with a name that is the help command word' do
        let(:name) { 'help' }
        let(:want) { ['patterns: help is a command word'] }

        it 'says a name that is the help command word' do
          expect(faults).to eq(want)
        end
      end

      context 'with a name that is the cukes command word' do
        let(:name) { 'cukes' }
        let(:want) { ['patterns: cukes is a command word'] }

        it 'says a name that is the cukes command word' do
          expect(faults).to eq(want)
        end
      end

      context 'with a name that is the langs command word' do
        let(:name) { 'langs' }
        let(:want) { ['patterns: langs is a command word'] }

        it 'says a name that is the langs command word' do
          expect(faults).to eq(want)
        end
      end

      context 'with a good block' do
        it('says nothing for a good block') { expect(faults).to eq(want) }
      end
    end
  end
end
