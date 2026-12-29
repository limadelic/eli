module Eli
  module Claude
    module Md
      module Limits
        RSpec.describe Bullets do
          subject(:findings) do
            found = regions.flat_map do |region|
              described_class.new(region, rules).findings
            end
            found.map { |finding| [finding.line, finding.region, finding.text] }
          end

          let(:regions) { [region('Mars', bullets)] }
          let(:bullets) { [bullet(2)] }
          let(:rules) { {} }
          let(:want) { [] }

          def region(name, bullets)
            item = Region.new(name)
            item.bullets.concat(bullets)
            item
          end

          def bullet(line, mark = '-', depth = 0, text = 'a')
            Bullet.new(line, mark, depth, text)
          end

          def dashes(count, first = 2, depth = 0)
            (first...first + count).map { |line| bullet(line, '-', depth) }
          end

          context 'with no keys' do
            let(:bullets) { [bullet(2, '*')] }

            it('gives no findings') { expect(findings).to eq(want) }
          end

          context 'with bullets of other marks' do
            let(:rules) { { 'mark' => '-' } }
            let(:bullets) do
              [bullet(2), bullet(3, '*', 0, 'b'), bullet(4, '+', 0, 'c')]
            end
            let(:want) do
              [[3, 'Mars', 'mark * is not -'], [4, 'Mars', 'mark + is not -']]
            end

            it('gives a finding for each mark') { expect(findings).to eq(want) }
          end

          context 'without a mark key' do
            let(:rules) { { 'max' => 7 } }
            let(:bullets) { [bullet(2, '*')] }

            it('gives no finding') { expect(findings).to eq(want) }
          end

          context 'with bullets at the max' do
            let(:rules) { { 'max' => 7 } }
            let(:bullets) { dashes(7) }

            it('gives no finding') { expect(findings).to eq(want) }
          end

          context 'with a bullet over the max' do
            let(:rules) { { 'max' => 7 } }
            let(:bullets) { dashes(8) }
            let(:want) { [[9, 'Mars', 'bullets 8 > 7']] }

            it('gives one finding') { expect(findings).to eq(want) }
          end

          context 'with a wrong mark and a bullet too many' do
            let(:rules) { { 'mark' => '-', 'max' => 1 } }
            let(:regions) { [region('Io', [bullet(2), bullet(3, '*')])] }
            let(:want) do
              [[3, 'Io', 'mark * is not -'], [3, 'Io', 'bullets 2 > 1']]
            end

            it('gives the mark before the max') { expect(findings).to eq(want) }
          end

          context 'with two regions at the max' do
            let(:rules) { { 'max' => 7 } }
            let(:regions) do
              [region('Mars', dashes(7)), region('Moon', dashes(7, 10))]
            end

            it('counts each region on its own') { expect(findings).to eq(want) }
          end

          context 'with bullets nested under the top ones' do
            let(:rules) { { 'max' => 7 } }
            let(:bullets) { [bullet(2), *dashes(10, 3, 2)] }

            it('counts only the top depth') { expect(findings).to eq(want) }
          end

          context 'with no region name' do
            let(:rules) { { 'max' => 7 } }
            let(:regions) { [region(nil, dashes(8, 1))] }
            let(:want) { [[8, nil, 'bullets 8 > 7']] }

            it('leaves the name out') { expect(findings).to eq(want) }
          end

          context 'with a bullet over the chars' do
            let(:rules) { { 'chars' => 255 } }
            let(:bullets) { [bullet(2, '-', 0, 'a' * 256)] }
            let(:want) { [[2, 'Mars', 'chars 256 > 255']] }

            it('gives a finding') { expect(findings).to eq(want) }
          end

          context 'with a bullet at the chars' do
            let(:rules) { { 'chars' => 255 } }
            let(:bullets) { [bullet(2, '-', 0, 'a' * 255)] }

            it('counts chars without the mark') { expect(findings).to eq(want) }
          end

          context 'with a bullet at the chars and the mark' do
            let(:rules) { { 'mark' => '-', 'chars' => 255 } }
            let(:bullets) { [bullet(2), bullet(3, '-', 0, 'a' * 255)] }

            it('gives no finding') { expect(findings).to eq(want) }
          end
        end
      end
    end
  end
end
