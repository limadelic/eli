require_relative '../check'
require_relative '../../../../config/disk'
require_relative '../../offense'

module Eli
  module Claude
    module Local
      module Rules
        module Plan
          class Refs < Check
            Disk = Config::Disk
            ID = 'local/plans'.freeze
            RULE = '- Each [key] in riley or todo has a Plans row: ' \
                   'a file in plans/<fork>/ or ~/.claude/plans/.'
            USED = /\[([a-z]+)\](?!\()/
            BOX = /\A- \[x\]/
            PLAN = /\A- ([a-z]+): (\S.*)/
            USING = [RILEY, TODO].freeze

            def offenses(rows)
              return [] unless @file == 'fork'

              plans = plan_rows(rows)
              found = [*marks(rows, plans), *plans.filter_map { |p| judge(p) }]
              items = found.map { |row, text| offense(row, text) }
              items + orphans(rows, plans)
            end

            private

            def fork
              File.basename(@path, '.md').delete_prefix('CLAUDE.local.')
            end

            def plan_rows(rows)
              owned = rows.select { |row| row.owner == PLANS }
              owned.filter_map do |row|
                key, rest = PLAN.match(row.text)&.captures
                [key, clean(path_of(rest)), row] if key
              end
            end

            def path_of(rest)
              return rest[/\S+/] unless rest.include?(', ')

              rest.split(', ').last
            end

            def clean(path)
              tidy = Disk.clean(path)
              path.end_with?('/') ? "#{tidy}/" : tidy
            end

            def marks(rows, plans)
              keys = plans.map(&:first)
              found = used(rows).reject { |key, _| keys.include?(key) }
              found.map { |key, row| [row, "[#{key}] has no plan"] }
            end

            def used(rows)
              using = rows.select { |row| USING.include?(row.owner) }
              using.flat_map do |row|
                keys = row.text.sub(BOX, '- ').scan(USED).flatten
                keys.map { |key| [key, row] }
              end
            end

            def judge(plan)
              key, path, row = plan
              full = locate(path)
              text = fault(key, path, full)
              [row, text] if text
            end

            def fault(key, path, full)
              return "#{key} is not in plans/#{fork}/" unless inside?(full)
              return "#{key} has a name too long for a file" if Disk.long?(full)

              "#{key} has no file #{path}" unless Disk.file?(full)
            end

            def orphans(rows, plans)
              dir = Disk.join(folder, "plans/#{fork}")
              return [] unless Disk.directory?(dir) && Disk.readable?(dir)

              listed = plans.map { |_, path, _| locate(path) }
              line = plans_line(rows)
              unlisted(dir, listed).map { |name| orphan(line, name) }
            end

            def plans_line(rows)
              rows.find { |row| row.text == PLANS }&.line || 1
            end

            def orphan(line, name)
              text = "plans/#{fork}/#{name} has no Plans row"
              Offense.new(line:, id: ID, text:)
            end

            def unlisted(dir, listed)
              names = Disk.children(dir).select { |name| name.end_with?('.md') }
              names.sort.reject do |name|
                full = Disk.join(dir, name)
                listed.include?(full) || !Disk.file?(full)
              end
            end

            def inside?(full)
              [Disk.join(folder, "plans/#{fork}/"), home('~/.claude/plans/')]
                .any? { |dir| full.start_with?(dir) }
            end

            def locate(path)
              return path if path.start_with?('/')
              return home(path) if path.start_with?('~/')

              Disk.join(folder, path)
            end

            def home(path)
              Disk.join(Disk.expand('~'), path.delete_prefix('~/'))
            end

            def folder
              File.dirname(Disk.expand(@path))
            end
          end
        end
      end
    end
  end
end
