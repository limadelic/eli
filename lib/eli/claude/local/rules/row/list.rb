require_relative '../check'
module Eli
  module Claude
    module Local
      module Rules
        module Row
          class List < Check
            ID = 'local/list'.freeze
            RULE = '- A line in a list section is an item.'

            def wide? = true

            def flag?(row)
              !row.item && listed?(row)
            end

            def message(row)
              title = row.owner.delete_prefix('## ')
              %("#{title}" is a list, this line is not an item)
            end

            private

            def rulings(rows)
              rows.select(&:block)
            end

            def listed?(row)
              @template.bulleted.key?(row.owner)
            end
          end
        end
      end
    end
  end
end
