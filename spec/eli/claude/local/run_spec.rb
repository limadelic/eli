module Eli
  module Claude
    module Local
      RSpec.describe Run do
        Texts = Files::Texts
        let(:error) { Output::Error }
        let(:config) { Object.new }
        let(:texts) { Object.new }
        let(:targets) { Object.new }
        let(:check) { 0 }
        let(:stack) { anything }
        let(:msg) { '.eli.yml does not parse' }
        let(:keyed) do
          %w[
            notes.md /sol/a.md short/SKILL.md /moon/notes.md B.md a.md
            beside/CLAUDE.local.md vault/CLAUDE.local.md
          ]
        end

        before do
          stub(config).check { check }
          stub(config).local { {} }
          stub(Texts).new(local: {}) { texts }
          stub(Config::Layers::Stack).new(stack, '/home') { config }
          stub(described_class::Targets).new { targets }
          stub(described_class::Disk).unread('vault/cell', 'vault/cell') do
            'vault/cell cannot be read, check its permissions'
          end
          stub(described_class::Disk).unread('locked.md', 'locked.md') do
            'locked.md cannot be read, check its permissions'
          end
          keyed.each { |path| lay(path, offense(2, 'local/keyed', 'x')) }
          lay('CLAUDE.local.md', offense(3, 'bullet', 'x'))
          lay(
            'lines.md',
            offense(5, 'bullet', 'y'), offense(2, 'local/keyed', 'x')
          )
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
          lay('sun/CLAUDE.local.md', offense(2, 'bullet', 'x'))
          stub(described_class::Disk).read('wide.md') { raise Config::Utf16 }
        end

        def run(*argv, dir: nil, files: {})
          out, err = [], []
          terminal(out, err)
          fake(files)
          code = described_class.new(argv, dir || '/moon', '/home').code
          [code, joined(out), joined(err)]
        end

        def terminal(out, err)
          stub(described_class::Terminal).say { |line| out << line }
          stub(described_class::Terminal).warn { |line| err << line }
        end

        def fake(files)
          lists(files)
          stub(targets).bare? { files.fetch(:bare, false) }
          stub(targets).mode { files[:mode] }
          stub(targets).shown { |name| files.dig(:shown, name) || name }
        end

        def lists(files)
          stub(targets).good { files.fetch(:good, []) }
          stub(targets).unread { files.fetch(:unread, []) }
          stub(targets).missing { files.fetch(:missing, []) }
          stub(targets).names { files.fetch(:names, []) }
        end

        def joined(lines) = lines.map { |line| "#{line}\n" }.join

        def offense(line, id, text) = Offense.new(line:, id:, text:)

        def lay(path, *offenses, modes: [nil])
          src = "text of #{path}"
          stub(described_class::Disk).read(path) { src }
          scan_text(src, path, offenses, modes)
        end

        def scan_text(src, path, found, modes)
          modes.each do |mode|
            stub(Scan).new(src, texts, path:, mode:) do
              stub!.offenses { found }
            end
          end
        end

        {
          'a named file' => [
            %w[notes.md], 1, "notes.md:2 local/keyed x\n", '', nil,
            { good: %w[notes.md] }
          ],
          'an absolute path' => [
            %w[/sol/a.md], 1, "/sol/a.md:2 local/keyed x\n", '', nil,
            { good: %w[/sol/a.md] }
          ],
          'a bullet' => [
            %w[CLAUDE.local.md], 1, "CLAUDE.local.md:3 bullet x\n", '', nil,
            { good: %w[CLAUDE.local.md] }
          ],
          'a SKILL.md path' => [
            %w[short/SKILL.md], 1, "short/SKILL.md:2 local/keyed x\n", '', nil,
            { good: %w[short/SKILL.md] }
          ],
          'a path in a folder' => [
            %w[/moon/notes.md], 1, "/moon/notes.md:2 local/keyed x\n", '', nil,
            { good: %w[/moon/notes.md] }
          ],
          'offenses in line order' => [
            %w[lines.md], 1, "lines.md:2 local/keyed x\nlines.md:5 bullet y\n",
            '', nil, { good: %w[lines.md] }
          ],
          'offenses sorted by file order' => [
            %w[B.md a.md], 1, "a.md:2 local/keyed x\nB.md:2 local/keyed x\n",
            '', nil, { good: %w[B.md a.md] }
          ],
          'ids on one line' => [
            %w[pair.md], 1,
            "pair.md:3 local/keyed x\npair.md:3 local/shape x\n", '', nil,
            { good: %w[pair.md] }
          ],
          'a SKILL.md beside a local' => [
            %w[beside], 1, "beside/CLAUDE.local.md:2 local/keyed x\n", '', nil,
            { good: %w[beside/CLAUDE.local.md] }
          ],
          'a null byte' => [
            %w[nul.md], 1, "nul.md:4 local/nul a\0b\n", '', nil,
            { good: %w[nul.md] }
          ],
          'a fork file' => [
            %w[fork mars], 1, "/moon/CLAUDE.local.mars.md:5 local/nohuman x\n",
            '', nil, { good: %w[/moon/CLAUDE.local.mars.md] }
          ],
          'a bare role with a need' => [
            %w[role], 1, "/r/CLAUDE.local.md:1 local/role needs role\n", '',
            '/r',
            {
              good: %w[/r/CLAUDE.local.md], bare: true, mode: 'role',
              names: %w[/r/CLAUDE.local.md]
            }
          ],
          'a bare gig with a need' => [
            %w[gig], 1, "/g/CLAUDE.local.md:1 local/gig needs gig\n", '', '/g',
            {
              good: %w[/g/CLAUDE.local.md], bare: true, mode: 'gig',
              names: %w[/g/CLAUDE.local.md]
            }
          ],
          'an offense and a missing path' => [
            %w[nope.md CLAUDE.local.md], 2, "CLAUDE.local.md:3 bullet x\n",
            "no file nope.md, check the path\n", nil,
            { good: %w[CLAUDE.local.md], missing: %w[nope.md] }
          ],
          'an offense beside an empty folder' => [
            %w[dry sun], 2, "sun/CLAUDE.local.md:2 bullet x\n",
            "no file dry/CLAUDE.local.md, check the path\n", nil,
            {
              good: %w[sun/CLAUDE.local.md], missing: %w[dry],
              shown: { 'dry' => 'dry/CLAUDE.local.md' }
            }
          ],
          'a folder in a folder' => [
            %w[vault], 2, "vault/CLAUDE.local.md:2 local/keyed x\n",
            "vault/cell cannot be read, check its permissions\n", nil,
            { good: %w[vault/CLAUDE.local.md], unread: %w[vault/cell] }
          ],
          'a bare local' => [
            [], 0, "/moon/CLAUDE.local.md is clean\n", '', nil,
            {
              good: %w[/moon/CLAUDE.local.md], bare: true,
              names: %w[/moon/CLAUDE.local.md]
            }
          ],
          'a bare role' => [
            %w[role], 0, "/moon/CLAUDE.local.md is clean\n", '', nil,
            {
              good: %w[/moon/CLAUDE.local.md], bare: true, mode: 'role',
              names: %w[/moon/CLAUDE.local.md]
            }
          ],
          'a bare gig' => [
            %w[gig], 0, "/moon/CLAUDE.local.md is clean\n", '', nil,
            {
              good: %w[/moon/CLAUDE.local.md], bare: true, mode: 'gig',
              names: %w[/moon/CLAUDE.local.md]
            }
          ],
          'a silent folder with only a fork local' => [
            %w[silent], 0, '', '', nil,
            { good: %w[silent/CLAUDE.local.mars.md] }
          ],
          'a missing path' => [
            %w[nope.md], 2, '', "no file nope.md, check the path\n", nil,
            { missing: %w[nope.md] }
          ],
          'a missing path with a slash' => [
            %w[CLAUDE.local.md/], 2, '',
            "no file CLAUDE.local.md/, check the path\n", nil,
            { missing: %w[CLAUDE.local.md/] }
          ],
          'a missing fork' => [
            %w[fork nope], 2, '',
            "no file /moon/CLAUDE.local.nope.md, check the path\n", nil,
            { bare: true, missing: %w[/moon/CLAUDE.local.nope.md] }
          ],
          'a missing bare local' => [
            [], 2, '',
            "no file /bare/CLAUDE.local.md, check the path\n", '/bare',
            { bare: true, missing: %w[/bare/CLAUDE.local.md] }
          ],
          'a folder named like a local' => [
            [], 2, '',
            "no file /shelf/CLAUDE.local.md, check the path\n", '/shelf',
            { bare: true, missing: %w[/shelf/CLAUDE.local.md] }
          ],
          'an empty folder' => [
            %w[dry], 2, '',
            "no file dry/CLAUDE.local.md, check the path\n", nil,
            { missing: %w[dry], shown: { 'dry' => 'dry/CLAUDE.local.md' } }
          ],
          'a slash folder' => [
            %w[slash/], 2, '',
            "no file slash/CLAUDE.local.md, check the path\n", nil,
            {
              missing: %w[slash/],
              shown: { 'slash/' => 'slash/CLAUDE.local.md' }
            }
          ],
          'a folder with only a .bak' => [
            %w[bak], 2, '',
            "no file bak/CLAUDE.local.md, check the path\n", nil,
            { missing: %w[bak], shown: { 'bak' => 'bak/CLAUDE.local.md' } }
          ],
          'a folder with only a CLAUDE.md' => [
            %w[claude], 2, '',
            "no file claude/CLAUDE.local.md, check the path\n", nil,
            {
              missing: %w[claude],
              shown: { 'claude' => 'claude/CLAUDE.local.md' }
            }
          ],
          'a folder with only a SKILL.md' => [
            %w[skill], 2, '',
            "no file skill/CLAUDE.local.md, check the path\n", nil,
            {
              missing: %w[skill],
              shown: { 'skill' => 'skill/CLAUDE.local.md' }
            }
          ],
          'a file that cannot be read' => [
            %w[locked.md], 2, '',
            "locked.md cannot be read, check its permissions\n", nil,
            { unread: %w[locked.md] }
          ],
          'a file that is not UTF-8' => [
            %w[wide.md], 2, '', "wide.md is not UTF-8, save it as UTF-8\n", nil,
            { good: %w[wide.md] }
          ]
        }.each do |name, (argv, code, stdout, stderr, dir, files)|
          it name do
            expect(run(*argv, dir:, files:)).to eq([code, stdout, stderr])
          end
        end

        context 'with a path that Disk cannot find' do
          let(:out) { run('dead.md', files: { missing: %w[dead.md] }) }
          let(:stderr) { "dead.md cannot be read, its link is dead\n" }

          before do
            mock(described_class::Disk).absent('dead.md', 'dead.md') do
              'dead.md cannot be read, its link is dead'
            end
          end

          it 'shows the sentence of Disk and returns 2' do
            expect(out).to eq([2, '', stderr])
          end
        end

        context 'with an unknown key' do
          let(:check) { 2 }
          let(:files) do
            {
              good: %w[/moon/CLAUDE.local.md], bare: true,
              names: %w[/moon/CLAUDE.local.md]
            }
          end

          it 'exits 2' do
            expect(run(dir: '/moon', files:).first).to eq(2)
          end

          it 'prints no clean line' do
            expect(run(dir: '/moon', files:)[1]).to eq('')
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
