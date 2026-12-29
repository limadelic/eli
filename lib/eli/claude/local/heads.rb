require_relative 'rules/check'
module Eli
  module Claude
    module Local
      module Heads
        SINGLE = Rules::Check::SINGLE
        TITLE = /\A# /

        module_function

        def leader(heads, head)
          heads.find { |other| other.text == head.text }
        end

        def unique(heads)
          heads.select { |head| leader(heads, head).equal?(head) }
        end

        def titled(heads)
          heads.select do |head|
            head.top && TITLE.match?(head.text) && head.text != SINGLE
          end
        end

        def untitled(heads)
          titles = titled(heads)
          heads.reject { |head| titles.any? { |title| title.equal?(head) } }
        end

        def owner(heads, row)
          heads.select { |head| head.line < row.line }.last
        end
      end
    end
  end
end
