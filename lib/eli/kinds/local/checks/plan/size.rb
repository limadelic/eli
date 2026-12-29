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
              found.map { |item| finding(item) }
            end

            private

            def document
              Document.new(@text)
            end

            def finding(item)
              Finding.new(line: item.line, id: ID, text: item.text)
            end
          end
        end
      end
    end
  end
end
