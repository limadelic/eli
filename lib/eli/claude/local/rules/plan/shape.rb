require_relative '../check'
require_relative 'outline'
require_relative '../../../../config/template'
require_relative '../../offense'
require_relative '../../heads'
require_relative '../order'
require_relative '../once'

module Eli
  module Claude
    module Local
      module Rules
        module Plan
          class Shape < Check
            Template = Config::Template
            ID = 'plan/shape'.freeze

            def offenses(rows)
              heads = rows.select(&:heading?)
              found = [*missing(heads), *unknown(heads)]
              found += [*order(heads), *empty(heads, rows)]
              found.map { |line, text| Offense.new(line:, id: ID, text:) }
            end

            private

            def names
              @names ||= Template.sections(Outline.path).map do |title|
                "## #{title}"
              end
            end

            def missing(heads)
              names.reject { |name| heads.any? { |head| head.text == name } }
                .map { |name| [1, %(a plan has no "#{name}")] }
            end

            def unknown(heads)
              Heads.untitled(heads).filter_map do |head|
                next if names.include?(head.text)

                [head.line, not_section(head, choice(names))]
              end
            end

            def order(heads)
              Order.new(names, 'core').pairs(heads) +
                Once.new(names, 'core').pairs(heads)
            end

            def empty(heads, rows)
              Heads.unique(heads).filter_map do |head|
                next unless names.include?(head.text)
                next if filled?(heads, rows, head)

                [head.line, %("#{head.shown}" is empty)]
              end
            end

            def filled?(heads, rows, head)
              rows.any? do |row|
                row.mark && Heads.owner(heads, row).equal?(head)
              end
            end
          end
        end
      end
    end
  end
end
