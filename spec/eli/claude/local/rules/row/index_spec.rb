module Eli
  module Claude
    module Local
      module Rules
        module Row
          RSpec.describe Index do
            subject(:index) { described_class.new(nil) }

            let(:text) { '- mars: moon' }
            let(:rows) { [row('## Locals', 1), item(2)] }
            let(:found) do
              index.offenses(rows).map(&:to_a)
            end
            let(:path) do
              'must be a full .md path, from / and not ~'
            end
            let(:form) { 'row must be "- <fork name>: <abs path>"' }

            def row(text, line, owner: nil)
              found = Object.new
              { line:, text:, owner:, ruled?: text.start_with?('-') }
                .each { |name, value| stub(found, name).returns(value) }
              found
            end

            def item(line) = row(text, line, owner: '## Locals')

            it('flags a row that is not a path') do
              expect(found).to eq([[2, 'local/index', path]])
            end

            context 'with a row that has no colon' do
              let(:text) { '- mars moon' }

              it('flags the form') do
                expect(found).to eq([[2, 'local/index', form]])
              end
            end

            context 'with a row that is not a rule' do
              let(:text) { 'mars: moon' }

              it('leaves it') { expect(found).to eq([]) }
            end

            context 'with an absolute path that is not md' do
              let(:text) { '- mars: /moon/sol.txt' }

              it('flags the path') do
                expect(found).to eq([[2, 'local/index', path]])
              end
            end

            context 'with a colon and no space' do
              let(:text) { '- mars:/moon/sol.md' }

              it('flags the form') do
                expect(found).to eq([[2, 'local/index', form]])
              end
            end

            context 'with an absolute md path' do
              let(:text) { '- mars: /moon/sol.md' }

              it('leaves it') { expect(found).to eq([]) }
            end

            context 'with a fork mark' do
              let(:text) { '- moon ⑂ pluto: /moon/pluto.md' }

              it('leaves it') { expect(found).to eq([]) }
            end

            context 'with a path that does not exist' do
              let(:text) { '- moon: /moon/missing.md' }

              it('leaves it') { expect(found).to eq([]) }
            end
          end
        end
      end
    end
  end
end
