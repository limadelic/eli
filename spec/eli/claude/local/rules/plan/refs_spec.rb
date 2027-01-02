module Eli
  module Claude
    module Local
      module Rules
        module Plan
          RSpec.describe Refs do
            subject(:found) do
              described_class.new(nil, file, path).offenses(rows)
                .map { |offense| [offense.line, offense.text] }
            end

            let(:texts) { found.map(&:last) }

            let(:file) { 'fork' }
            let(:path) { '/mars/CLAUDE.local.moon.md' }
            let(:riley) { Object.new }
            let(:plans) { Object.new }
            let(:rows) { [riley, plans] }
            let(:owner) { '## Riley' }
            let(:riley_text) { '- ship: it' }
            let(:plan) { "- cut: #{rest}" }
            let(:rest) { raw }
            let(:raw) { 'plans/moon/cut.md' }
            let(:clean_to) { raw }
            let(:full) { '/mars/plans/moon/cut.md' }
            let(:there) { true }
            let(:want) { [] }
            let(:dir) { '/mars/plans/moon' }
            let(:dir_there) { false }
            let(:names) { [] }
            let(:old) { '/mars/plans/moon/old.md' }
            let(:readable) { true }

            before do
              stub(described_class::Disk).readable?(dir) { readable }
              stub(riley).owner { owner }
              stub(riley).text { riley_text }
              stub(riley).line { 2 }
              stub(plans).owner { '## Plans' }
              stub(plans).text { plan }
              stub(plans).line { 4 }
              stub(described_class::Disk).expand('~') { '/home' }
              stub(described_class::Disk).expand(path) { path }
              stub(described_class::Disk).clean(raw) { clean_to }
              stub(described_class::Disk).file?(full) { there }
              stub(described_class::Disk).directory?(dir) { dir_there }
              stub(described_class::Disk).children(dir) { names }
            end

            context 'when the file is not a fork' do
              let(:file) { 'core' }

              it 'gives no offense outside a fork' do
                expect(texts).to eq([])
              end
            end

            context 'when a riley key has no plan' do
              let(:riley_text) { '- ship: [cut] now' }
              let(:plan) { '' }

              it 'flags the key with no plan' do
                expect(texts).to eq(['[cut] has no plan'])
              end
            end

            context 'when a riley key has a plan' do
              let(:riley_text) { '- "Cut [cut]."' }

              it 'leaves a mark with a plan file' do
                expect(texts).to eq([])
              end
            end

            context 'when a todo row has a checkbox' do
              let(:owner) { '## Todo' }
              let(:riley_text) { '- [x] ship: it' }
              let(:plan) { '' }

              it 'leaves a checkbox in the todo' do
                expect(texts).to eq([])
              end
            end

            context 'when a todo row has a link' do
              let(:owner) { '## Todo' }
              let(:riley_text) { '- read: [cut](https://x.y/cut)' }
              let(:plan) { '' }

              it 'leaves a link in the todo' do
                expect(texts).to eq([])
              end
            end

            context 'when the local is in a folder of the home' do
              let(:path) { '/home/mars/CLAUDE.local.moon.md' }
              let(:dir) { '/home/mars/plans/moon' }
              let(:raw) { '~/mars/plans/moon/cut.md' }
              let(:full) { '/home/mars/plans/moon/cut.md' }

              it 'reads a ~/ plan path from the home' do
                expect(texts).to eq([])
              end
            end

            context 'when the fork name has dots' do
              let(:path) { '/mars/CLAUDE.local.a.b.md' }
              let(:dir) { '/mars/plans/a.b' }
              let(:raw) { 'plans/a.b/cut.md' }
              let(:full) { '/mars/plans/a.b/cut.md' }

              it 'keeps the plans folder of a dotted fork name' do
                expect(texts).to eq([])
              end
            end

            context 'when a plan is only in the folder where you stand' do
              let(:there) { false }
              let(:want) { ['cut has no file plans/moon/cut.md'] }

              before { stub(described_class::Disk).file?(raw) { true } }

              it 'gives the exact offense' do
                expect(texts).to eq(want)
              end
            end

            context 'with a fork plan that is not in its folder' do
              let(:riley_text) { '- note: [mars] x' }
              let(:plan) { '- mars: moon/sol.md' }
              let(:raw) { 'moon/sol.md' }
              let(:full) { '/mars/moon/sol.md' }
              it 'gives the line and the text' do
                expect(found).to eq([[4, 'mars is not in plans/moon/']])
              end
            end

            context 'with a fork plan whose file is missing' do
              let(:riley_text) { '- note: [mars] x' }
              let(:plan) { '- mars: plans/moon/mars.md' }
              let(:raw) { 'plans/moon/mars.md' }
              let(:full) { '/mars/plans/moon/mars.md' }
              let(:there) { false }
              let(:want) { [[4, 'mars has no file plans/moon/mars.md']] }

              it 'gives the line and the text' do
                expect(found).to eq(want)
              end
            end

            context 'with a used key that has no plan' do
              let(:riley_text) { '- note: [sol] x' }
              let(:plan) { '- mars: plans/moon/mars.md' }
              let(:raw) { 'plans/moon/mars.md' }
              let(:full) { '/mars/plans/moon/mars.md' }
              let(:there) { false }

              let(:pairs) do
                [
                  [2, '[sol] has no plan'],
                  [4, 'mars has no file plans/moon/mars.md']
                ]
              end

              it 'gives the line and the text of each offense' do
                expect(found).to eq(pairs)
              end
            end

            context 'when a plan folder has a file with no row' do
              let(:dir_there) { true }
              let(:rows) { [riley, plans, heading] }
              let(:heading) { Object.new }
              let(:names) { %w[old.md cut.md] }

              before do
                stub(heading).owner { nil }
                stub(heading).text { '## Plans' }
                stub(heading).line { 3 }
              end

              context 'when the file is in the folder' do
                before { stub(described_class::Disk).file?(old) { true } }
                let(:want) { [[3, 'plans/moon/old.md has no Plans row']] }

                it 'gives the file at the line of Plans' do
                  expect(found).to eq(want)
                end

                context 'when the local has no Plans section' do
                  let(:rows) { [riley, plans] }

                  let(:want) { [[1, 'plans/moon/old.md has no Plans row']] }

                  it 'gives the file at line 1' do
                    expect(found).to eq(want)
                  end
                end

                context 'when the files are not in name order' do
                  let(:names) { %w[zed.md old.md cut.md] }
                  let(:zed) { '/mars/plans/moon/zed.md' }

                  let(:old_text) { 'plans/moon/old.md has no Plans row' }
                  let(:zed_text) { 'plans/moon/zed.md has no Plans row' }

                  before { stub(described_class::Disk).file?(zed) { true } }

                  it 'gives the files sorted by name' do
                    expect(texts).to eq([old_text, zed_text])
                  end
                end

                context 'when a name is not an md file' do
                  let(:names) { %w[old.md notes.txt] }

                  it 'gives only the md file' do
                    expect(texts).to eq(['plans/moon/old.md has no Plans row'])
                  end
                end
              end

              context 'when the folder is not there' do
                let(:dir_there) { false }

                it 'gives no offense and no crash' do
                  expect(found).to eq([])
                end
              end

              context 'when the folder cannot be read' do
                let(:readable) { false }

                it 'gives no offense and no crash' do
                  expect(found).to eq([])
                end
              end

              context 'when a name is not a file' do
                before { stub(described_class::Disk).file?(old) { false } }

                it 'gives no offense for a folder named like a plan' do
                  expect(found).to eq([])
                end
              end
            end

            table = {
              'keeps the slash of a folder' => {
                raw: 'plans/moon/', clean_to: 'plans/moon',
                full: '/mars/plans/moon/', there: false,
                want: ['cut has no file plans/moon/']
              },
              'keeps the slash of a file' => {
                raw: 'plans/moon/ok.md/', clean_to: 'plans/moon/ok.md',
                full: '/mars/plans/moon/ok.md/', there: false,
                want: ['cut has no file plans/moon/ok.md/']
              },
              'flags a path that climbs out' => {
                raw: 'plans/moon/../sol/cut.md', clean_to: 'plans/sol/cut.md',
                full: '/mars/plans/sol/cut.md',
                want: ['cut is not in plans/moon/']
              },
              'flags a relative path out to a file' => {
                raw: 'plans/moon/../../x.md', clean_to: 'x.md',
                full: '/mars/x.md',
                want: ['cut is not in plans/moon/']
              },
              'flags a full path out to a file' => {
                raw: '/mars/plans/moon/../../x.md', clean_to: '/x.md',
                full: '/x.md',
                want: ['cut is not in plans/moon/']
              },
              'flags a ~/ path out to a file' => {
                raw: '~/mars/plans/moon/../../x.md', clean_to: '~/mars/x.md',
                full: '/home/mars/x.md', want: ['cut is not in plans/moon/']
              },
              'flags a home plan in another folder' => {
                raw: '~/other/cut.md', full: '/home/other/cut.md',
                want: ['cut is not in plans/moon/']
              },
              'flags a home path out of home plans' => {
                raw: '~/.claude/plans/../x.md', clean_to: '~/.claude/x.md',
                full: '/home/.claude/x.md', want: ['cut is not in plans/moon/']
              },
              'keeps a .. that stays in the folder' => {
                raw: 'plans/moon/a/../cut.md', clean_to: 'plans/moon/cut.md'
              },
              'reads a home plan in the home plans' => {
                raw: '~/.claude/plans/cut.md',
                full: '/home/.claude/plans/cut.md'
              },
              'reads a full plan path as it is' => {
                raw: '/mars/plans/moon/cut.md'
              },
              'reads the path after a comma' => {
                rest: 'what it is, plans/moon/cut.md',
                clean_to: 'plans/moon/cut.md'
              },
              'reads the path after the last comma' => {
                rest: 'a, b, plans/moon/cut.md', clean_to: 'plans/moon/cut.md'
              },
              'reads a plan row with no comma' => {},
              'reads a path with a space after the comma' => {
                rest: 'what it is, plans/moon/my cut.md',
                raw: 'plans/moon/my cut.md',
                clean_to: 'plans/moon/my cut.md',
                full: '/mars/plans/moon/my cut.md'
              },
              'flags a plan missing beside the local' => {
                there: false, want: ['cut has no file plans/moon/cut.md']
              },
              'flags a home plan with no file' => {
                raw: '~/.claude/plans/gone.md',
                full: '/home/.claude/plans/gone.md',
                there: false, want: ['cut has no file ~/.claude/plans/gone.md']
              },
              'names the path after a comma when missing' => {
                rest: 'what it is, plans/moon/gone.md',
                raw: 'plans/moon/gone.md',
                clean_to: 'plans/moon/gone.md',
                full: '/mars/plans/moon/gone.md', there: false,
                want: ['cut has no file plans/moon/gone.md']
              },
              'gives an offense for a null byte' => {
                raw: "plans/moon/a\0b.md", full: "/mars/plans/moon/a\0b.md",
                there: false, want: ["cut has no file plans/moon/a\0b.md"]
              },
              'names a plan whose file name is too long' => {
                raw: "plans/moon/#{'m' * 256}.md", there: false,
                want: ['cut has a name too long for a file']
              }
            }

            table.each do |name, row|
              context name do
                row.each { |key, value| let(key) { value } }

                it 'gives the exact offense or none' do
                  expect(texts).to eq(want)
                end
              end
            end
          end
        end
      end
    end
  end
end
