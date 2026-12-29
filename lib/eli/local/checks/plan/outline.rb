module Eli
  module Local
    module Checks
      module Plan
        class Outline
          def initialize(name)
            @data = TemplateFile.data(name)
          end

          def bulleted
            sections.filter_map do |title, body|
              ["## #{title}", body['bullets']] if body&.dig('bullets')
            end.to_h
          end

          def boxed
            sections.filter_map do |title, body|
              "## #{title}" if body&.dig('checkbox')
            end
          end

          def lines
            @data['lines']
          end

          private

          def sections
            Template.table(@data)
          end
        end
      end
    end
  end
end
