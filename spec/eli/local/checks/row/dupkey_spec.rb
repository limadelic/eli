module Eli
  module Local
    module Checks
      module Row
        RSpec.describe Dupkey do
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
          let(:exit_hit) do
            [4, 'local/dupkey', 'repeats key error exit, keep one']
          end
          let(:moon_hit) { [4, 'local/dupkey', 'repeats key moon, keep one'] }
          let(:foo_hit) { [3, 'local/dupkey', 'repeats key foo, keep one'] }

          def row(line, text, owner = '## Rules')
            Local.row(line:, text:, owner:)
          end

          def found(*rows)
            check.hits(rows).map { |hit| [hit.line, hit.id, hit.text] }
          end

          it('leaves distinct keys') do
            expect(found(error_a, error_b)).to eq(want)
          end

          it('leaves a key in two sections') do
            expect(found(todo, rules)).to eq(want)
          end

          it('flags a repeated key') do
            expect(found(exit_a, exit_b)).to eq([exit_hit])
          end

          it('flags a key after two keys') do
            expect(found(*mixed)).to eq([exit_hit])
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
            expect(found(*dated)).to eq([moon_hit])
          end

          it('flags a locals key') do
            expect(found(foo_a, foo_b)).to eq([foo_hit])
          end
        end
      end
    end
  end
end
