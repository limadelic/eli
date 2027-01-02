module Eli
  module Claude
    module Local
      RSpec.describe Rules::Row::Dupkey do
        subject(:check) { described_class.new(nil) }

        let(:want) { [] }
        let(:error_a) { row(2, '- error exit: a') }
        let(:error_b) { row(3, '- error code: b') }
        let(:todo) { row(2, '- cukes: a', '## Todo') }
        let(:rules) { row(4, '- cukes: b') }
        let(:exit_a) { row(3, '- error exit: a') }
        let(:exit_b) { row(4, '- error exit: b') }
        let(:mixed) { [error_a, error_b, exit_b] }
        let(:bare_a) { row(2, '- plain words') }
        let(:bare_b) { row(3, '- more words') }
        let(:date_a) { row(2, '- Dec 21: a') }
        let(:date_b) { row(3, '- Dec 21: b') }
        let(:time_a) { row(2, '- 2025-12-21 10:30: a') }
        let(:time_b) { row(3, '- 2025-12-21 10:30: b') }
        let(:moon_a) { row(2, '- moon: a') }
        let(:moon_c) { row(4, '- moon: c') }
        let(:dated) { [moon_a, date_b, moon_c] }
        let(:foo_a) { row(2, '- foo: /moon/foo.md', '## Locals') }
        let(:foo_b) { row(3, '- foo: /moon/bar.md', '## Locals') }
        let(:tone_a) { row(2, '- Tone: calm') }
        let(:tone_b) { row(3, '- tone: calm') }
        let(:tone_found) do
          [3, 'local/dupkey', 'repeats key tone, cut the old one']
        end
        let(:exit_found) do
          [4, 'local/dupkey', 'repeats key error exit, cut the old one']
        end
        let(:moon_found) do
          [4, 'local/dupkey', 'repeats key moon, cut the old one']
        end
        let(:foo_found) do
          [3, 'local/dupkey', 'repeats key foo, cut the old one']
        end

        def row(line, text, owner = '## Rules')
          Row.new(line:, text:, owner:)
        end

        def found(*rows)
          check.offenses(rows).map(&:to_a)
        end

        it('leaves distinct keys') do
          expect(found(error_a, error_b)).to eq(want)
        end

        it('leaves a key in two sections') do
          expect(found(todo, rules)).to eq(want)
        end

        it('flags a repeated key') do
          expect(found(exit_a, exit_b)).to eq([exit_found])
        end

        it('flags a key again in other case') do
          expect(found(tone_a, tone_b)).to eq([tone_found])
        end

        it('flags a key after two keys') do
          expect(found(*mixed)).to eq([exit_found])
        end

        it('leaves two keyless rows') do
          expect(found(bare_a, bare_b)).to eq(want)
        end

        it('leaves a dated key twice') do
          expect(found(date_a, date_b)).to eq(want)
        end

        it('leaves a timed key twice') do
          expect(found(time_a, time_b)).to eq(want)
        end

        it('flags a key past a date') do
          expect(found(*dated)).to eq([moon_found])
        end

        it('flags a locals key') do
          expect(found(foo_a, foo_b)).to eq([foo_found])
        end
      end
    end
  end
end
