module Eli
  module Claude
    module Local
      RSpec.describe Run do
        let(:error) { Output::Error }
        let(:walk) { Object.new }
        let(:config) { Object.new }
        let(:texts) { Object.new }
        let(:check) { 0 }
        let(:stack) { anything }
        let(:msg) { '.eli.yml does not parse' }

        before do
          stub(config).check { check }
          stub(config).merged { {} }
          stub(Texts).new(local: {}) { texts }
          stub(Config::Layers::Stack).new(stack, '/home') { config }
          stub(described_class::Walk).new { walk }
          lay('notes.md', offense(2, 'local/keyed', 'x'))
          lay('/sol/a.md', offense(2, 'local/keyed', 'x'))
          lay('CLAUDE.local.md', offense(3, 'bullet', 'x'))
          lay('short/SKILL.md', offense(2, 'local/keyed', 'x'))
          lay('/moon/notes.md', offense(2, 'local/keyed', 'x'))
          lay(
            'lines.md',
            offense(5, 'bullet', 'y'), offense(2, 'local/keyed', 'x')
          )
          lay('B.md', offense(2, 'local/keyed', 'x'))
          lay('a.md', offense(2, 'local/keyed', 'x'))
          lay(
            'pair.md',
            offense(3, 'local/shape', 'x'), offense(3, 'local/keyed', 'x')
          )
          lay('nul.md', offense(4, 'local/nul', "a\0b"))
          lay('/moon/CLAUDE.local.md', modes: [nil, 'role', 'gig'])
          role = offense(1, 'local/role', 'needs role')
          gig = offense(1, 'local/gig', 'needs gig')
          lay('/r/CLAUDE.local.md', role, modes: ['role'])
          lay('/g/CLAUDE.local.md', gig, modes: ['gig'])
          lay('/moon/CLAUDE.local.mars.md', offense(5, 'local/nohuman', 'x'))
          lay('silent/CLAUDE.local.mars.md')
          lay('beside/CLAUDE.local.md', offense(2, 'local/keyed', 'x'))
          lay('sun/CLAUDE.local.md', offense(2, 'bullet', 'x'))
          lay('locked.md', offense(1, 'local/keyed', 'x'), open: false)
          ask('wide.md', open: true)
          stub(described_class::Disk).read('wide.md') { raise Config::Utf16 }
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
          lay('vault/CLAUDE.local.md', offense(2, 'local/keyed', 'x'))
        end

        def run(*argv, dir: nil)
          out, err = [], []
          stub(described_class::Terminal).say { |line| out << line }
          stub(described_class::Terminal).warn { |line| err << line }
          code = described_class.new(argv, dir || '/moon', '/home').code
          [code, joined(out), joined(err)]
        end

        def joined(lines) = lines.map { |line| "#{line}\n" }.join

        def offense(line, id, text) = Offense.new(line:, id:, text:)

        def lay(path, *offenses, modes: [nil], open: true)
          ask(path, open:)
          scan_text(path, offenses, modes)
        end

        def ask(path, open:)
          stub(described_class::Disk).directory?(path) { false }
          stub(described_class::Disk).exist?(path) { true }
          stub(described_class::Walk).open?(path) { open }
          stub(walk).targets([path]) { [path] }
        end

        def scan_text(path, hits, modes)
          src = "text of #{path}"
          stub(described_class::Disk).read(path) { src }
          modes.each do |mode|
            stub(texts).scan(src, path:, mode:) { hits }
          end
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

        {
          'a named file' => [%w[notes.md], 1, "notes.md:2 local/keyed x\n", ''],
          'an absolute path' =>
            [%w[/sol/a.md], 1, "/sol/a.md:2 local/keyed x\n", ''],
          'a bullet' =>
            [%w[CLAUDE.local.md], 1, "CLAUDE.local.md:3 bullet x\n", ''],
          'a SKILL.md path' =>
            [%w[short/SKILL.md], 1, "short/SKILL.md:2 local/keyed x\n", ''],
          'a path in a folder' =>
            [%w[/moon/notes.md], 1, "/moon/notes.md:2 local/keyed x\n", ''],
          'offenses in line order' => [
            %w[lines.md], 1,
            "lines.md:2 local/keyed x\nlines.md:5 bullet y\n", ''
          ],
          'offenses sorted by file order' => [
            %w[B.md a.md], 1,
            "a.md:2 local/keyed x\nB.md:2 local/keyed x\n", ''
          ],
          'ids on one line' => [
            %w[pair.md], 1,
            "pair.md:3 local/keyed x\npair.md:3 local/shape x\n", ''
          ],
          'a SKILL.md beside a local' =>
            [%w[beside], 1, "beside/CLAUDE.local.md:2 local/keyed x\n", ''],
          'a null byte' => [%w[nul.md], 1, "nul.md:4 local/nul a\0b\n", ''],
          'a fork file' => [
            %w[fork mars], 1,
            "/moon/CLAUDE.local.mars.md:5 local/nohuman x\n", ''
          ],
          'a bare role with a need' => [
            %w[role], 1, "/r/CLAUDE.local.md:1 local/role needs role\n", '',
            '/r'
          ],
          'a bare gig with a need' => [
            %w[gig], 1, "/g/CLAUDE.local.md:1 local/gig needs gig\n", '',
            '/g'
          ],
          'an offense and a missing path' => [
            %w[nope.md CLAUDE.local.md], 2,
            "CLAUDE.local.md:3 bullet x\n", "no file nope.md\n"
          ],
          'an offense beside an empty folder' => [
            %w[dry sun], 2,
            "sun/CLAUDE.local.md:2 bullet x\n", "no file dry/CLAUDE.local.md\n"
          ],
          'a folder in a folder' => [
            %w[vault], 2, "vault/CLAUDE.local.md:2 local/keyed x\n",
            "vault/cell cannot be read\n"
          ],
          'a bare local' => [[], 0, "/moon/CLAUDE.local.md is clean\n", ''],
          'a bare role' => [
            %w[role], 0, "/moon/CLAUDE.local.md is clean\n", ''
          ],
          'a bare gig' => [%w[gig], 0, "/moon/CLAUDE.local.md is clean\n", ''],
          'a silent folder with only a fork local' => [%w[silent], 0, '', ''],
          'a missing path' => [%w[nope.md], 2, '', "no file nope.md\n"],
          'a missing path with a slash' =>
            [%w[CLAUDE.local.md/], 2, '', "no file CLAUDE.local.md/\n"],
          'a missing fork' =>
            [%w[fork nope], 2, '', "no file /moon/CLAUDE.local.nope.md\n"],
          'a missing bare local' =>
            [[], 2, '', "no file /bare/CLAUDE.local.md\n", '/bare'],
          'a folder named like a local' =>
            [[], 2, '', "no file /shelf/CLAUDE.local.md\n", '/shelf'],
          'an empty folder' =>
            [%w[dry], 2, '', "no file dry/CLAUDE.local.md\n"],
          'a slash folder' =>
            [%w[slash/], 2, '', "no file slash/CLAUDE.local.md\n"],
          'a folder with only a .bak' =>
            [%w[bak], 2, '', "no file bak/CLAUDE.local.md\n"],
          'a folder with only a CLAUDE.md' =>
            [%w[claude], 2, '', "no file claude/CLAUDE.local.md\n"],
          'a folder with only a SKILL.md' =>
            [%w[skill], 2, '', "no file skill/CLAUDE.local.md\n"],
          'a file that cannot be read' =>
            [%w[locked.md], 2, '', "locked.md cannot be read\n"],
          'a file that is not UTF-8' =>
            [%w[wide.md], 2, '', "wide.md is not UTF-8\n"]
        }.each do |name, (argv, code, stdout, stderr, dir)|
          it name do
            expect(run(*argv, dir:)).to eq([code, stdout, stderr])
          end
        end

        context 'with a config fault' do
          let(:check) { raise error, msg }
          let(:stack) { '/fault' }

          before { dont_allow(Scan).new }

          it 'stops with the fault and lints nothing' do
            expect { run('notes.md', dir: '/fault') }.to raise_error(error, msg)
          end
        end
      end
    end
  end
end
