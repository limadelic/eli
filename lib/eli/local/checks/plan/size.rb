require_relative 'outline'

module Eli
  module Local
    module Checks
      module Plan
        class Size < Check
          Lines = Eli::Checks::Lines
          Document = Eli::Md::Document
          ID = 'plan/size'.freeze

          def initialize(text)
            super(Outline.new('plan'))
            @text = text
          end

          def hits(_rows)
            found = Lines.new(document, @rules.lines).faults
            found.map { |fault| to_hit(fault) }
          end

          private

          def document
            Document.new(@text)
          end

          def to_hit(fault)
            Hit.new(line: fault.line, id: ID, text: fault.text)
          end
        end
      end
    end
  end
end
