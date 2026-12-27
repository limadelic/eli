module Eli
  module Local
    module Checks
      module Plan
        class Outline
          def initialize(name)
            @name = name
          end

          def bulleted
            Hash.try_convert(Template.data(@name)['sections']).to_h
              .filter_map do |title, body|
                ["## #{title}", body['bullets']] if body&.dig('bullets')
              end.to_h
          end
        end
      end
    end
  end
end
