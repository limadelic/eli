require_relative 'outline'
require_relative '../../../../schema/checks'

module Eli
  module Kinds
    module Local
      module Checks
        module Plan
          class Size < Check
            Lines = Schema::Checks::Lines
            Document = Eli::Claude::Md::Document
            ID = 'plan/size'.freeze

            def initialize(text)
              super(Outline.new('plan'))
              @text = text
            end

            def findings(_rows)
              found = Lines.new(document, @rules.lines).findings
              found.map { |finding| to_hit(finding) }
            end

            private

            def document
              Document.new(@text)
            end

            def to_hit(finding)
              Finding.new(line: finding.line, id: ID, text: finding.text)
            end
          end
        end
      end
    end
  end
end
