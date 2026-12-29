require_relative '../../../../schema/template'
require_relative '../../../../schema/template_file'

module Eli
  module Claude
    module Local
      module Rules
        module Plan
          class Outline
            include Schema

            def self.path
              File.expand_path('../../../../schema/templates/plan.yml', __dir__)
            end

            def initialize(path = self.class.path)
              @data = TemplateFile.data(path)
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
end
