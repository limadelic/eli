require_relative '../../../spec_helper'

module Eli
  module Claude
    module Patterns
      RSpec.describe Template do
        def template(rel = '{name}.md')
          described_class.new(rel)
        end

        {
          'matches a file of the template' => ['nova.md', true],
          'does not match a file of another shape' => ['nova.txt', false],
          'does not match a file past the template' => ['nova.mdx', false],
          'does not match an empty name' => ['.md', false],
          'reads a dot in the template as a literal dot' => ['novaxmd', false]
        }.each do |title, (file, expected)|
          it(title) { expect(template.match?(file)).to eq(expected) }
        end

        it 'gives the text of the name slot' do
          expect(template.name('nova.md')).to eq('nova')
        end

        it 'gives nil for a file that does not match' do
          expect(template.name('nova.txt')).to eq(nil)
        end

        it 'takes the name at the end of a template' do
          expect(template('L-{name}').name('L-nova')).to eq('nova')
        end

        it 'does not match text before the template' do
          expect(template('L-{name}').match?('xL-nova')).to eq(false)
        end

        it 'matches a template without a slot to its own name' do
          expect(template('CLAUDE.md').match?('CLAUDE.md')).to eq(true)
        end

        it 'leaves the folder of the template out of the match' do
          expect(template('dir/{name}.md').match?('nova.md')).to eq(true)
        end
      end
    end
  end
end
