module Eli
  module Local
    module Checks
      module Plan
        class Shape < Check
          ID = 'plan/shape'.freeze

          def hits(rows)
            heads = rows.select(&:heading?)
            found = [*missing(heads), *unknown(heads)]
            found += [*order(heads), *empty(heads, rows)]
            found.map { |line, text| Hit.new(line:, id: ID, text:) }
          end

          private

          def names
            @names ||= Template.sections('plan').map { |title| "## #{title}" }
          end

          def missing(heads)
            names.reject { |name| heads.any? { |head| head.text == name } }
              .map { |name| [1, %(a plan has no "#{name}")] }
          end

          def unknown(heads)
            Heads.untitled(heads).filter_map do |head|
              next if names.include?(head.text)

              text = %("#{head.shown}" is not a section, use #{choice(names)})
              [head.line, text]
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
              row.ruled? && Heads.owner(heads, row).equal?(head)
            end
          end
        end
      end
    end
  end
end
