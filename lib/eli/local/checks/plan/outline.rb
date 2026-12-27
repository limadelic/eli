module Eli
  module Local
    module Checks
      module Plan
        class Outline
          def initialize(name)
            @name = name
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
            Template.data(@name)['lines']
          end

          private

          def sections
            Hash.try_convert(Template.data(@name)['sections']).to_h
          end
        end
      end
    end
  end
end
