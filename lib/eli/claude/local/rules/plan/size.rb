require_relative '../check'
require_relative '../../../md/document'
require_relative 'outline'
require_relative '../../../md/limits/lines'
require_relative '../../finding'

module Eli
  module Claude
    module Local
      module Rules
        module Plan
          class Size < Check
            Lines = Eli::Claude::Md::Limits::Lines
            Document = Eli::Claude::Md::Document
            ID = 'plan/size'.freeze

            def initialize(text)
              super(Outline.new)
              @text = text
            end

            def findings(_rows)
              found = Lines.new(document, @template.lines).findings
              found.map { |item| sized(item) }
            end

            private

            def document
              Document.new(@text)
            end

            def sized(item)
              Finding.new(line: item.line, id: ID, text: item.text)
            end
          end
        end
      end
    end
  end
end
