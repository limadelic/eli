require_relative '../../../spec_helper'

module Eli
  module Claude
    module Patterns
      RSpec.describe Folder do
        before do
          tree('full', have: %i[claude skill agent])
          tree('empty')
          stat("empty/empty\0.md")
          stat("empty/CLAUDE\0.md")
          tree('noskill', have: %i[claude agent])
          tree('locked', have: %i[claude], open: false, read: false)
          tree('shut/moon', 'moon', dir: false)
          stat('shut', dir: true, open: false)
          tree('unread', have: %i[claude], read: false)
          regular('full/~moon.md', true, true)
          stat('empty/empty', open: false, read: false)
          regular('empty/empty/empty.md', false, false)
          tree('gone', dir: false)
          tree('a$\\&b')
          tree('.', 'moon')
          stat('unread/shut', dir: true, open: false)
          stat('unread/shut/unread.md')
          stat('/g', dir: true)
          stat('/g/CLAUDE.md', exist: true, read: false)
          stub(File).expand_path('isdir', cwd) { '/r/isdir' }
          stat('isdir', dir: true)
          stat('isdir/CLAUDE.md', dir: true)
          { '/h/CLAUDE.md' => false, '/h' => true, '/' => true }
            .each { |path, dir| stat(path, dir:) }
        end

        let(:cwd) { '/w' }

        before { stub(described_class::Disk).cwd { cwd } }
        let(:none) { [] }
        let(:empty) { missing('empty') }
        let(:noskill) { [skill_gone('noskill')] }
        let(:nul_local) { ["empty solo/local has no file empty\0.md"] }
        let(:twice) { ['empty solo/local has no file empty/empty.md'] }
        let(:tilde_file) { [[:local, 'full/~moon.md', 'full/~moon.md']] }
        let(:dot) { missing('.', 'moon') }
        let(:dollar) { missing('a$\\&b') }
        let(:home_missing) { ['full solo/claude has no file ~/CLAUDE.md'] }
        let(:gone) { missing('gone') }
        let(:nul_claude) { ["empty solo/claude has no file CLAUDE\0.md"] }
        let(:claude_file) { [[:claude, 'full/CLAUDE.md', 'full/CLAUDE.md']] }
        let(:home_file) { [[:claude, '/g/CLAUDE.md', '~/CLAUDE.md']] }
        let(:home_locked) { ['~/CLAUDE.md'] }
        let(:unread) { ['unread/CLAUDE.md'] }
        let(:stuck) { ['locked'] }
        let(:parent) { ['shut'] }
        let(:stuck_unread) { ['unread/shut', 'unread/CLAUDE.md'] }
        let(:claude_dir) { ['isdir/CLAUDE.md'] }

        def stat(path, dir: false, open: true, exist: dir, read: true)
          stub(described_class::Disk).directory?(path) { dir }
          stub(described_class::Disk).executable?(path) { open }
          stub(described_class::Disk).exist?(path) { exist }
          stub(described_class::Disk).readable?(path) { read }
        end

        def tree(name, real = name, have: [], dir: true, open: true, read: true)
          stub(File).expand_path(name, cwd) { "/r/#{real}" }
          stat(name, dir: dir, open: open)
          subs(name, real).each { |path| stat(path, dir: dir) }
          files(name, real).each { |k, p| regular(p, have.include?(k), read) }
        end

        def regular(path, exist, read) = stat(path, exist:, read:, open: false)

        def subs(name, real)
          base = "#{name}/.claude"
          [base, "#{base}/agents", "#{base}/skills", "#{base}/skills/#{real}"]
        end

        def files(name, real)
          {
            claude: "#{name}/CLAUDE.md",
            skill: "#{name}/.claude/skills/#{real}/SKILL.md",
            agent: "#{name}/.claude/agents/#{real}.md"
          }
        end

        def solo_rows
          [
            [:claude, 'CLAUDE.md'],
            [:skill, '.claude/skills/{name}/SKILL.md'],
            [:agent, '.claude/agents/{name}.md']
          ]
        end

        def solo(folder:, rows: solo_rows, home: '/h')
          described_class.new('solo', folder, rows, home)
        end

        def got(call, **input) = solo(**input).public_send(call)

        def missing(name, real = name)
          [
            "#{name} solo/claude has no file CLAUDE.md",
            skill_gone(name, real),
            "#{name} solo/agent has no file .claude/agents/#{real}.md"
          ]
        end

        def skill_gone(name, real = name)
          "#{name} solo/skill has no file .claude/skills/#{real}/SKILL.md"
        end

        {
          lines: {
            'gives no line for a folder with all its files' =>
              [{ folder: 'full' }, :none],
            'gives a line for each missing file in table order' =>
              [{ folder: 'empty' }, :empty],
            'gives a line for a missing skill only' =>
              [{ folder: 'noskill' }, :noskill],
            'gives a line for a path with a null byte' =>
              [
                { folder: 'empty', rows: [[:local, "{name}\0.md"]] },
                :nul_local
              ],
            'takes the name of the real folder for a dot' =>
              [{ folder: '.' }, :dot],
            'keeps the dollar signs and backslashes of a folder name' =>
              [{ folder: 'a$\\&b' }, :dollar],
            'gives a line for a home file that is missing' =>
              [
                { folder: 'full', rows: [[:claude, '~/CLAUDE.md']] },
                :home_missing
              ],
            'gives the missing lines of a folder that is not there' =>
              [{ folder: 'gone' }, :gone],
            'gives no line for a folder that cannot be entered' =>
              [{ folder: 'locked' }, :none],
            'gives no line under a locked parent folder' =>
              [{ folder: 'shut/moon', rows: [[:claude, 'CLAUDE.md']] }, :none],
            'gives a line for a row with a null byte in its name' =>
              [
                { folder: 'empty', rows: [[:claude, "CLAUDE\0.md"]] },
                :nul_claude
              ],
            'gives a line with every {name} of a row replaced' =>
              [
                { folder: 'empty', rows: [[:local, '{name}/{name}.md']] },
                :twice
              ]
          },
          locked: {
            'locks a file that is there but cannot be read' =>
              [{ folder: 'unread' }, :unread],
            'locks a folder where a file is' =>
              [
                { folder: 'isdir', rows: [[:claude, 'CLAUDE.md']] },
                :claude_dir
              ],
            'locks a folder that cannot be entered' =>
              [{ folder: 'locked' }, :stuck],
            'locks a folder that cannot be entered with no rows' =>
              [{ folder: 'locked', rows: [] }, :stuck],
            'locks a parent folder that cannot be entered' =>
              [
                { folder: 'shut/moon', rows: [[:claude, 'CLAUDE.md']] },
                :parent
              ],
            'locks nothing in a folder that is not there' =>
              [{ folder: 'gone' }, :none],
            'a file that is not executable is not locked' =>
              [{ folder: 'full' }, :none],
            'lists a stuck folder before an unreadable file' =>
              [
                {
                  folder: 'unread',
                  rows: [[:claude, 'CLAUDE.md'], [:local, 'shut/{name}.md']]
                },
                :stuck_unread
              ],
            'lists an unreadable home file by its home path' =>
              [
                {
                  folder: 'full', rows: [[:claude, '~/CLAUDE.md']],
                  home: '/g'
                },
                :home_locked
              ]
          },
          files: {
            'gives the files that are there' =>
              [
                { folder: 'full', rows: [[:claude, 'CLAUDE.md']] },
                :claude_file
              ],
            'gives a home file by its disk path' =>
              [
                {
                  folder: 'full', rows: [[:claude, '~/CLAUDE.md']],
                  home: '/g'
                },
                :home_file
              ],
            'gives a row that starts with a tilde by its folder path' =>
              [{ folder: 'full', rows: [[:local, '~moon.md']] }, :tilde_file],
            'gives no file where a folder is' =>
              [{ folder: 'isdir', rows: [[:claude, 'CLAUDE.md']] }, :none],
            'gives no file under a folder that cannot be entered' =>
              [{ folder: 'locked', rows: [[:claude, 'CLAUDE.md']] }, :none]
          }
        }.each do |call, rows|
          rows.each do |name, (input, want)|
            it(name) { expect(got(call, **input)).to eq(public_send(want)) }
          end
        end
      end
    end
  end
end
