module Eli
  module Kinds
    module Local
      module Checks
        class Once
          RULE = '- Each section is used one time.'

          def self.rule(_rules = nil)
            RULE
          end

          def initialize(sections, kind)
            @names = kind == 'core' ? sections : sections.drop(1)
          end

          def pairs(heads)
            heads.filter_map do |head|
              next unless @names.include?(head.text)

              lead = Heads.leader(heads, head)
              [head.line, message(head, lead)] unless lead.equal?(head)
            end
          end

          private

          def message(head, lead)
            %("#{head.shown}" is already at line #{lead.line})
          end
        end
      end
    end
  end
end
