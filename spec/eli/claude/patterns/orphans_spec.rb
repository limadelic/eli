require_relative '../../../spec_helper'

module Eli
  module Claude
    module Patterns
      RSpec.describe Orphans do
        let(:none) { [] }
        let(:sol) { [no_row('moon/sol', 'CLAUDE.local.sol.md')] }
        let(:tpl) { [no_row('moon/tpl', 'L-sol.md')] }
        let(:locals) { [no_row('moon', 'sol.md')] }
        let(:locked_dir) { ['moon/locked'] }
        let(:cell) { ['moon/cell/locked'] }
        let(:pair) do
          [
            no_row('moon/pair', 'CLAUDE.local.amy.md'),
            no_row('moon/pair', 'CLAUDE.local.zed.md')
          ]
        end

        def orphan(folder: 'moon/sol', rel: 'CLAUDE.local.{name}.md', skip: [])
          described_class.new(folder, rel, skip)
        end

        def lines(names: ['nova'], **input) = orphan(**input).lines(names)

        def locked(**input) = orphan(**input).locked

        def no_row(folder, path) = "#{folder} fork/local #{path} has no row"

        def folder(path, *names, dirs: [], readable: true)
          dir(path, readable:)
          stub(described_class::Disk).children(path) { names }
          names.each do |name|
            stub_file(File.join(path, name), !dirs.include?(name))
          end
        end

        def dir(path, readable: true)
          stub(described_class::Disk).directory?(path) { true }
          stub(described_class::Disk).readable?(path) { readable }
        end

        def stub_file(path, file)
          stub(described_class::Disk).file?(path) { file }
        end

        def gone(path) = stub(described_class::Disk).directory?(path) { false }

        before do
          folder('moon/sol/.', 'CLAUDE.local.sol.md')
          folder('moon/nova/.', 'CLAUDE.local.nova.md')
          folder('moon/claude/.', 'CLAUDE.md')
          folder('moon/index/.', 'CLAUDE.local.md')
          folder(
            'moon/dirs/.', 'CLAUDE.local.sol.md', dirs: ['CLAUDE.local.sol.md']
          )
          folder('moon/tpl/.', 'L-sol.md', 'CLAUDE.local.sol.md')
          folder('moon/pair/.', 'CLAUDE.local.zed.md', 'CLAUDE.local.amy.md')
          folder('moon/locals', 'sol.md')
          folder('moon/locked/.', 'CLAUDE.local.sol.md', readable: false)
          dir('moon/cell/locked', readable: false)
          dir('moon/listed/.')
          gone('moon/gone/.')
          gone("moon/nova/sub\0/CLAUDE.local.{name}.md")
          gone("moon/nova/CLAUDE.local.{name}\0.md")
        end

        {
          lines: {
            'a file with no row is an orphan' => [{}, :sol],
            'two orphans of a folder are listed in name order' =>
              [{ folder: 'moon/pair' }, :pair],
            'a file with a row is not an orphan' =>
              [{ folder: 'moon/nova' }, :none],
            'a file that is not a local is not an orphan' =>
              [{ folder: 'moon/claude' }, :none],
            'the index is not an orphan of a path that matches it' =>
              [{ folder: 'moon/index', rel: '{name}.md' }, :none],
            'a directory named like a local is not an orphan' =>
              [{ folder: 'moon/dirs' }, :none],
            'a skipped file is not an orphan' =>
              [{ skip: [/sol/] }, :none],
            'a skip row with a null byte skips nothing else' =>
              [{ skip: [/CLAUDE\0\.md/] }, :sol],
            'the path of the config decides the wanted names' =>
              [{ folder: 'moon/tpl', rel: 'L-{name}.md' }, :tpl],
            'the scope is the folder of the row' =>
              [{ folder: 'moon', rel: 'locals/{name}.md' }, :locals],
            'a home row gives no line' =>
              [{ rel: '~/L-{name}.md' }, :none],
            'a folder that cannot be listed has no lines' =>
              [{ folder: 'moon/locked' }, :none],
            'a row whose folder has a null byte gives no line' =>
              [
                { folder: 'moon/nova', rel: "sub\0/CLAUDE.local.{name}.md" },
                :none
              ],
            'a path with a null byte gives no line' =>
              [
                {
                  folder: 'moon/nova', rel: "CLAUDE.local.{name}\0.md",
                  names: ['sol']
                },
                :none
              ]
          },
          locked: {
            'a folder that cannot be listed is locked' =>
              [{ folder: 'moon/locked' }, :locked_dir],
            'a row in a subfolder that cannot be listed is locked by it' =>
              [{ folder: 'moon', rel: 'cell/locked/{name}.md' }, :cell],
            'a folder that is not there is not locked' =>
              [{ folder: 'moon/gone' }, :none],
            'a listed folder is not locked' =>
              [{ folder: 'moon/listed' }, :none],
            'gives no lock for a row whose folder has a null byte' =>
              [
                { folder: 'moon/nova', rel: "sub\0/CLAUDE.local.{name}.md" },
                :none
              ],
            'a home row gives no lock' =>
              [{ rel: '~/L-{name}.md' }, :none]
          }
        }.each do |call, rows|
          rows.each do |name, (input, want)|
            it(name) do
              expect(public_send(call, **input)).to eq(public_send(want))
            end
          end
        end
      end
    end
  end
end
