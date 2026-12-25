require 'pathname'

module Eli
  module Local
    module Checks
      class Plans < Check
        ID = 'local/plans'.freeze
        RULE = "- Each [key] in the riley or todo needs a Plans row, " \
               "and each row's file is under plans/<fork>/."
        USED = /\[([a-z]+)\](?!\()/
        BOX = /\A- \[x\]/
        PLAN = /\A- ([a-z]+): (\S+)/
        USING = [RILEY, TODO].freeze

        def hits(rows)
          return [] unless @kind == 'fork'

          plans = plan_rows(rows)
          found = [*marks(rows, plans), *plans.filter_map { |p| judge(p) }]
          found.map { |row, text| hit(row, text) }
        end

        private

        def fork
          File.basename(@file, '.md').delete_prefix('CLAUDE.local.')
        end

        def plan_rows(rows)
          owned = rows.select { |row| row.owner == PLANS }
          owned.filter_map do |row|
            key, path = PLAN.match(row.text)&.captures
            [key, clean(path), row] if key
          end
        end

        def clean(path)
          tidy = Pathname.new(path).cleanpath.to_s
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
          return [row, "#{key} is not in plans/#{fork}/"] unless inside?(path)

          [row, "#{key} has no file #{path}"] unless File.file?(path)
        end

        def inside?(path)
          path.start_with?("plans/#{fork}/")
        end
      end
    end
  end
end
