require_relative '../../../spec_helper'

module Eli
  module Claude
    module Patterns
      RSpec.describe Forks do
        before do
          @real = {}
          stub(described_class::Disk).same?(anything, anything) do |path, want|
            real(path) == real(want)
          end
          stub(described_class::Disk).real(anything) { |path| real(path) }
          ['/', '/h', '/far'].each { |path| stat(path, dir: true) }
          stat('/mond', dir: true, real: '/link')
          stat('/mond/nova.md')
          stat('/h/L-nova.md', exist: true)
          stat('/mond/L-nova.md', exist: true, real: '/link/L-nova.md')
          stat('/far/nova.md', exist: true)
          stat('/gone/nova.md')
          state('/clean', '/clean/L-nova.md')
          state('/bare', 'L-nova.md')
          state('/link', '/mond/L-nova.md')
          state('/other', '/far/nova.md')
          state('/alias', '/mond/L-nova.md', file: false, real: '/link')
          state('/named', '/mond/nova.md', file: false, real: '/link')
          state('/lost', '/gone/nova.md')
          state('/stray', '/gone/nova.md', lines: ['a file with no row'])
          state('/unread', '/gone/nova.md', unread: true, lines: ['an orphan'])
          state('/nul', "/nul/L-a\0b.md", name: "a\0b")
          stat("/nul/L-a\0b.md")
          state('/shut', '/shut/L-nova.md', locked: ['/shut'])
          state('/stuck', '/stuck/L-nova.md', open: false, locked: ['/stuck'])
          state('/closed', '/closed/L-nova.md', open: false)
          state('/none', '/far/nova.md')
          stat('/none/L-nova.md')
          state('/dot/.', '/gone/nova.md')
          stat('/dot', dir: true)
          home('/homed', '/h/L-nova.md')
          home('/astray', '/gone/nova.md')
          home('/tilde', '~/L-nova.md')
          skip('/mixed', 'CLAUDE.md', /claude/)
        end

        def stat(path, dir: false, open: true, exist: false, real: path)
          stub(described_class::Disk).directory?(path) { dir }
          stub(described_class::Disk).executable?(path) { open }
          stub(described_class::Disk).exist?(path) { exist }
          stub(described_class::Disk).readable?(path) { true }
          @real[path] = real
        end

        def real(path) = @real.fetch(path, path)

        def state(folder, path, open: true, unread: false,
          lines: [], locked: [],
          name: 'nova', skip_rows: [], file: true, real: folder)
          stat(folder, dir: true, open: open, real: real)
          stat("#{folder}/L-nova.md", exist: file)
          stat("#{folder}/CLAUDE.md", exist: folder != '/bare')
          index(folder, path, unread, name)
          orphans(folder, 'L-{name}.md', skip_rows, lines, locked, name)
        end

        def home(folder, path)
          stat(folder, dir: true)
          index(folder, path, false)
          orphans(folder, '~/L-{name}.md', [], [], [])
        end

        def skip(folder, rel, regex)
          mask = Object.new
          stub(mask).regex { regex }
          stub(Mask).new(rel) { mask }
          state(
            folder, "#{folder}/L-nova.md", lines: ['from its orphans'],
            skip_rows: [regex]
          )
        end

        def index(folder, path, unread, name = 'nova')
          file = reader(path, unread, name)
          stub(file).file { "#{folder}/CLAUDE.local.md" }
          stub(Index).new(file.file) { file }
        end

        def reader(path, unread, name = 'nova')
          file = Object.new
          stub(file).names { [name] }
          stub(file).path(name) { path }
          stub(file).unread? { unread }
          file
        end

        def orphans(folder, rel, skip, lines, locked, name = 'nova')
          orphan = Object.new
          stub(orphan).lines([name]) { lines }
          stub(Orphans).new(folder, rel, skip) { orphan }
          locks(folder, rel, locked)
        end

        def locks(folder, rel, locked)
          scope = Object.new
          stub(scope).locked { locked }
          stub(Scope).new(folder, rel) { scope }
        end

        def forks(folder, rows = [[:local, 'L-{name}.md']])
          described_class.new('fork', folder, rows, '/h')
        end

        def both = [[:local, 'L-{name}.md'], [:claude, 'CLAUDE.md']]
        def tilde_row = [[:local, '~/L-{name}.md']]
        def claude_row = [[:claude, 'CLAUDE.md']]

        {
          'a fork with its local is clean' => ['/clean', []],
          'a relative path in a row is reported' => [
            '/bare', ['/bare fork/local nova is L-nova.md, not /bare/L-nova.md']
          ],
          'a path through a linked folder is right' => ['/link', []],
          'a link to a missing file is right' => [
            '/alias', ['/alias fork/local has no file L-nova.md']
          ],
          'a link to another missing file is reported' => [
            '/named', [
              '/named fork/local nova is /mond/nova.md, not /named/L-nova.md',
              '/named fork/local has no file L-nova.md'
            ]
          ],
          'a row to another file that is there is reported' => [
            '/other', [
              '/other fork/local nova is /far/nova.md, not /other/L-nova.md'
            ]
          ],
          'a row with another path is reported' => [
            '/lost', [
              '/lost fork/local nova is /gone/nova.md, not /lost/L-nova.md'
            ]
          ],
          'a file with no row comes before the path lines' => [
            '/stray',
            [
              'a file with no row',
              '/stray fork/local nova is /gone/nova.md, not /stray/L-nova.md'
            ]
          ],
          'an index that cannot be read has no lines' => ['/unread', []],
          'a fork name with a null byte has no file' => [
            '/nul', ["/nul fork/local has no file L-a\0b.md"]
          ],
          'a wrong path comes before the missing file' => [
            '/none',
            [
              '/none fork/local nova is /far/nova.md, not /none/L-nova.md',
              '/none fork/local has no file L-nova.md'
            ]
          ],
          'a folder ending in a dot gives a wanted path without the dot' => [
            '/dot/.',
            ['/dot/. fork/local nova is /gone/nova.md, not /dot/L-nova.md']
          ]
        }.each do |title, (folder, expected)|
          it(title) { expect(forks(folder).lines).to eq(expected) }
        end

        {
          'a home local is checked in the home' => ['/homed', []],
          'a wrong row to a home local shows the full path' => [
            '/astray', [
              '/astray fork/local nova is /gone/nova.md, not /h/L-nova.md'
            ]
          ],
          'a home row is shown as written' => [
            '/tilde', [
              '/tilde fork/local nova is ~/L-nova.md, not /h/L-nova.md'
            ]
          ]
        }.each do |title, (folder, expected)|
          it(title) do
            expect(forks(folder, tilde_row).lines).to eq(expected)
          end
        end

        {
          'a folder that cannot be listed is locked' => ['/shut', ['/shut']],
          'a folder that cannot be entered is locked' =>
            ['/closed', ['/closed']],
          'an index that cannot be read is locked' => [
            '/unread', ['/unread/CLAUDE.local.md']
          ],
          'a folder locked by two rules is named once' =>
            ['/stuck', ['/stuck']],
          'a clean fork locks nothing' => ['/clean', []]
        }.each do |title, (folder, expected)|
          it(title) { expect(forks(folder).locked).to eq(expected) }
        end

        it 'the other rows are the skip list of the orphans' do
          expect(forks('/mixed', both).lines).to eq(['from its orphans'])
        end

        let(:wanted_files) { [[:fork, '/clean/L-nova.md', '/clean/L-nova.md']] }
        it 'gives only the local as a fork file' do
          expect(forks('/clean', both).files).to eq(wanted_files)
        end

        it 'a pattern with no local row checks only its files' do
          expect(forks('/clean', [[:claude, 'CLAUDE.md']]).lines).to eq([])
        end

        it 'a pattern with no local row locks nothing' do
          expect(forks('/clean', [[:claude, 'CLAUDE.md']]).locked).to eq([])
        end

        let(:wanted_lines) { ['/bare fork/claude has no file CLAUDE.md'] }
        it 'a pattern with no local row names a missing file' do
          expect(forks('/bare', claude_row).lines).to eq(wanted_lines)
        end
      end
    end
  end
end
