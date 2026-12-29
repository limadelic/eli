require_relative '../../../spec_helper'

module Eli
  module Claude
    module Patterns
      RSpec.describe Pattern do
        def path(rel = '{name}.md')
          described_class.new(rel)
        end

        {
          'matches a file of the path' => ['nova.md', true],
          'does not match a file of another shape' => ['nova.txt', false],
          'does not match a file past the path' => ['nova.mdx', false],
          'does not match an empty name' => ['.md', false],
          'reads a dot in the path as a literal dot' => ['novaxmd', false]
        }.each do |title, (file, expected)|
          it(title) { expect(path.match?(file)).to eq(expected) }
        end

        it 'gives the text of the name slot' do
          expect(path.name('nova.md')).to eq('nova')
        end

        it 'gives nil for a file that does not match' do
          expect(path.name('nova.txt')).to eq(nil)
        end

        it 'takes the name at the end of a path' do
          expect(path('L-{name}').name('L-nova')).to eq('nova')
        end

        it 'does not match text before the path' do
          expect(path('L-{name}').match?('xL-nova')).to eq(false)
        end

        it 'matches a path without a slot to its own name' do
          expect(path('CLAUDE.md').match?('CLAUDE.md')).to eq(true)
        end

        it 'leaves the folder of the path out of the match' do
          expect(path('dir/{name}.md').match?('nova.md')).to eq(true)
        end
      end
    end
  end
end
