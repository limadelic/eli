require_relative 'check'
require_relative '../heads'
module Eli
  module Claude
    module Local
      module Rules
        class Order
          LOCALS = Check::LOCALS
          FORK = [
            '## Riley', '## Plans', '## Cards', '## Todo', '## Rules'
          ].freeze

          def initialize(sections, file)
            @sections = file == 'fork' ? FORK : sections
            @ordered = file == 'fork' ? FORK.drop(2) : sections
          end

          def pairs(heads)
            kept = Heads.unique(heads)
            links = kept.filter_map { |head| link(kept, head) }
            links.map { |head, prev| [head.line, message(head, prev)] }
          end

          private

          def link(kept, head)
            return unless @ordered.include?(head.text)

            earlier = kept.take_while { |other| !other.equal?(head) }
            prev = earlier.find { |other| rank(other.text) > rank(head.text) }
            [head, prev] if prev
          end

          def rank(text)
            @sections.index(text) || -1
          end

          def message(head, prev)
            return %("#{head.shown}" must be the first section) if first?(head)

            %("#{head.shown}" must be before "#{prev.shown}")
          end

          def first?(head)
            head.text == LOCALS
          end
        end
      end
    end
  end
end
