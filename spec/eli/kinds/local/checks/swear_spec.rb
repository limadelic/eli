module Eli
  module Kinds
    module Local
      module Checks
        RSpec.describe Swear do
          subject(:check) { described_class.new(rules) }

          let(:rules) { Object.new }
          let(:rule) { '- A ruling has no swearing.' }
          let(:flag) { [2, 'local/swear', 'has a swear word, cut it'] }
          let(:swears) do
            %w[
              fuck fucking fucked fuckin fucks fuckers motherfucker shit shitty
              bullshit cojones cojonazos pinga pingas repinga puta putas mierda
              mofo mofos sht wtf
            ]
          end
          let(:inner) do
            %w[shitake computation Scunthorpe disputa]
              .map { |word| "- moon: #{word}" }
          end
          let(:marked) { ['- comet: shit', '- sol: shit', '- mars: shit'] }
          let(:main) { row(clean, 2) }
          let(:star) { row('* sol: shit', 3, ruled: false) }
          let(:pair) { [main, star] }
          let(:clean) { '- mars: main lane' }

          before { stub(rules).swears { swears } }

          def row(whole, line, ruled: true)
            found = Object.new
            { line:, whole:, owner: '## Rules', ruled?: ruled }
              .each { |name, value| stub(found, name).returns(value) }
            found
          end

          def found(*wholes)
            rows = wholes.map.with_index(2) { |whole, line| row(whole, line) }
            check.hits(rows).map { |hit| [hit.line, hit.id, hit.text] }
          end

          it('gives its rule') { expect(described_class.rule).to eq(rule) }

          it('leaves words inside other words') do
            expect(found(*inner)).to eq([])
          end

          it('flags a swear in capitals') do
            expect(found('- comet: SHIT')).to eq([flag])
          end

          %w[sht wtf pinga pingas cojones].each do |word|
            it("flags #{word} as a swear word") do
              expect(found("- comet: #{word}")).to eq([flag])
            end
          end

          it('leaves pingable, cojon and damn alone') do
            expect(found('- comet: pingable cojon damn')).to eq([])
          end

          %w[1shit _shit shit1 shit_].each do |word|
            it("leaves #{word} out") do
              expect(found("- comet: #{word}")).to eq([])
            end
          end

          context 'with a wrapped second line' do
            let(:wrapped) { '- moon: the wind is strong pingas today' }

            it('flags a swear') { expect(found(wrapped)).to eq([flag]) }
          end

          it('flags a swear on a deeper indented second line') do
            expect(found('- moon: the wind pingas today')).to eq([flag])
          end

          it('flags a swear on each of three rows') do
            expect(found(*marked).map(&:first)).to eq([2, 3, 4])
          end

          it('leaves a row with no swear') { expect(found(clean)).to eq([]) }

          it('leaves a star item with a swear') do
            expect(check.hits(pair)).to eq([])
          end

          context 'with no swears in the rules' do
            let(:swears) { [] }

            it('leaves a ruling with a swear word') do
              expect(found('- mars: shit')).to eq([])
            end
          end

          context 'with a swear word of the rules' do
            let(:swears) { %w[moon] }

            it('flags the word at its line') do
              expect(found('- mars: moon')).to eq([flag])
            end
          end

          context 'with a swear word in capitals in the rules' do
            let(:swears) { %w[FUCK] }

            it('flags the lowercase text at its line') do
              expect(found('- mars: fuck')).to eq([flag])
            end
          end

          context 'with an accent in capitals in the rules' do
            let(:swears) { %w[ÉPINGA] }
            let(:lower) { '- mars: éPINGA' }

            it('flags the same word in a row') do
              expect(found('- mars: ÉPINGA')).to eq([flag])
            end

            it('leaves the lower case accent') do
              expect(found(lower)).to eq([])
            end
          end

          context 'with a dot in a swear of the rules' do
            let(:swears) { %w[a.b] }

            it('leaves a word the dot does not match') do
              expect(found('- mars: axb')).to eq([])
            end
          end
        end
      end
    end
  end
end
