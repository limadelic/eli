module Eli
  module Claude
    module Local
      module Files
        RSpec.describe Targets do
          let(:walk) { Object.new }

          before do
            stub(described_class::Walk).new { walk }
            ask('notes.md')
            ask('/moon/notes.md')
            ask('CLAUDE.local.md')
            ask('/moon/CLAUDE.local.md')
            ask('/r/CLAUDE.local.md')
            ask('beside/CLAUDE.local.md')
            ask('sun/CLAUDE.local.md')
            ask('silent/CLAUDE.local.mars.md')
            ask('locked.md', open: false)
            ask('vault/CLAUDE.local.md')
            gone('nope.md')
            gone('CLAUDE.local.md/')
            gone('/moon/CLAUDE.local.nope.md')
            gone('/bare/CLAUDE.local.md')
            shelf('/shelf/CLAUDE.local.md')
            shelf('dry')
            shelf('slash/')
            shelf('bak', 'bak/CLAUDE.local.md.bak')
            shelf('claude', 'claude/CLAUDE.md')
            shelf('skill', 'skill/SKILL.md')
            folder('silent', 'silent/CLAUDE.local.mars.md')
            folder('beside', 'beside/CLAUDE.local.md', 'beside/SKILL.md')
            stub(described_class::Disk).directory?('beside/SKILL.md') { false }
            folder('sun', 'sun/CLAUDE.local.md')
            folder('vault', 'vault/CLAUDE.local.md', 'vault/cell')
            stub(described_class::Disk).directory?('vault/cell') { true }
            stub(described_class::Walk).open?('vault/cell') { false }
          end

          def ask(path, open: true)
            stub(described_class::Disk).directory?(path) { false }
            stub(described_class::Disk).exist?(path) { true }
            stub(described_class::Walk).open?(path) { open }
            stub(walk).targets([path]) { [path] }
          end

          def folder(path, *found)
            stub(described_class::Disk).directory?(path) { true }
            stub(described_class::Disk).exist?(path) { true }
            stub(walk).targets([path]) { found }
          end

          def shelf(path, *found)
            folder(path, *found)
            found.each do |file|
              stub(described_class::Disk).directory?(file) { false }
            end
          end

          def gone(path)
            stub(described_class::Disk).directory?(path) { false }
            stub(described_class::Disk).exist?(path) { false }
          end

          def check(argv, dir, expected)
            expected.each do |key, value|
              expect(read(argv, dir, key)).to eq(value)
            end
          end

          def read(argv, dir, key)
            found = described_class.new(argv, dir || '/moon')
            return shown(found) if key == :shown

            found.public_send(key)
          end

          def shown(found)
            found.missing.map { |name| found.shown(name) }
          end

          {
            'a named file' => [%w[notes.md], nil, { good: %w[notes.md] }],
            'a path in a folder' =>
              [%w[/moon/notes.md], nil, { good: %w[/moon/notes.md] }],
            'a SKILL.md beside a local' =>
              [%w[beside], nil, { good: %w[beside/CLAUDE.local.md] }],
            'a folder in a folder' => [
              %w[vault], nil,
              { good: %w[vault/CLAUDE.local.md], unread: %w[vault/cell] }
            ],
            'a file that cannot be read' =>
              [%w[locked.md], nil, { good: [], unread: %w[locked.md] }],
            'a bare local' => [
              [], '/moon',
              {
                bare?: true, names: %w[/moon/CLAUDE.local.md],
                good: %w[/moon/CLAUDE.local.md]
              }
            ],
            'a bare role' => [
              %w[role], '/moon',
              { bare?: true, mode: 'role', names: %w[/moon/CLAUDE.local.md] }
            ],
            'a bare gig' => [
              %w[gig], '/moon',
              { bare?: true, mode: 'gig', names: %w[/moon/CLAUDE.local.md] }
            ],
            'a missing bare local' => [
              [], '/bare',
              {
                bare?: true, missing: %w[/bare/CLAUDE.local.md],
                shown: %w[/bare/CLAUDE.local.md]
              }
            ],
            'a missing path' =>
              [%w[nope.md], nil, { missing: %w[nope.md], shown: %w[nope.md] }],
            'a missing path with a slash' => [
              %w[CLAUDE.local.md/], nil,
              { missing: %w[CLAUDE.local.md/], shown: %w[CLAUDE.local.md/] }
            ],
            'a missing fork' => [
              %w[fork nope], '/moon',
              { bare?: true, missing: %w[/moon/CLAUDE.local.nope.md] }
            ],
            'a folder named like a local' => [
              [], '/shelf',
              { bare?: true, missing: %w[/shelf/CLAUDE.local.md] }
            ],
            'an empty folder' => [
              %w[dry], nil,
              { missing: %w[dry], shown: %w[dry/CLAUDE.local.md] }
            ],
            'a slash folder' => [
              %w[slash/], nil,
              { missing: %w[slash/], shown: %w[slash/CLAUDE.local.md] }
            ],
            'a folder with only a .bak' => [
              %w[bak], nil,
              { missing: %w[bak], shown: %w[bak/CLAUDE.local.md] }
            ],
            'a folder with only a CLAUDE.md' => [
              %w[claude], nil,
              { missing: %w[claude], shown: %w[claude/CLAUDE.local.md] }
            ],
            'a folder with only a SKILL.md' => [
              %w[skill], nil,
              { missing: %w[skill], shown: %w[skill/CLAUDE.local.md] }
            ],
            'a silent folder with only a fork local' => [
              %w[silent], nil,
              { good: %w[silent/CLAUDE.local.mars.md], missing: [] }
            ],
            'an offense beside an empty folder' => [
              %w[dry sun], nil,
              { good: %w[sun/CLAUDE.local.md], missing: %w[dry] }
            ]
          }.each do |name, (argv, dir, expected)|
            it(name) { check(argv, dir, expected) }
          end
        end
      end
    end
  end
end
