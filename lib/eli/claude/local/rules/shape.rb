require_relative 'check'
require_relative '../finding'
require_relative '../heads'
require_relative 'order'
require_relative 'once'
require_relative 'fork'
module Eli
  module Claude
    module Local
      module Rules
        class Shape < Check
          ID = 'local/shape'.freeze
          RULE = '- A core starts with "## Locals" when it has forks. ' \
                 'Then "## Riley", "## Todo" and "## Rules", in that order.'

          def findings(rows)
            heads = rows.select(&:heading?)
            found = [*oddities(heads), *order(heads), *strays(heads, rows)]
            [*found, *forks(heads)].map do |line, text|
              Finding.new(line:, id: ID, text:)
            end
          end

          private

          def sections
            @template.sections
          end

          def oddities(heads)
            return [] unless @kind == 'core'

            Heads.untitled(heads).filter_map do |head|
              text = reason(head)
              [head.line, text] if text
            end
          end

          def reason(head)
            return not_section(head, %("#{LOCALS}")) if head.text == SINGLE
            return if sections.include?(head.text)

            not_section(head, choice(sections))
          end

          def order(heads)
            Order.new(sections, @kind).pairs(heads) +
              Once.new(sections, @kind).pairs(heads)
          end

          def strays(heads, rows)
            loose = rows.select { |row| row.ruled? && bare?(heads, row) }
            loose.first(1).map do |row|
              [row.line, cue('row is under no section')]
            end
          end

          def bare?(heads, row)
            owner = Heads.owner(heads, row)
            owner.nil? || Heads.titled(heads).first.equal?(owner)
          end

          def cue(text)
            names = @kind == 'core' ? sections : sections.drop(1)
            "#{text}, use #{choice(names)}"
          end

          def forks(heads)
            return [] unless @kind == 'fork'

            Fork.new(sections).pairs(heads)
          end
        end
      end
    end
  end
end
