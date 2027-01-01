require_relative '../../config/template'

module Eli
  module Claude
    module Local
      class Texts
        Template = Config::Template
        PATH = File.expand_path('local.yml', __dir__)
        attr_reader :template

        BULLETS = {
          'mark' => :text, 'max' => :number, 'chars' => :number
        }.freeze
        SECTION = { 'bullets' => BULLETS }.freeze

        def self.keys(_data)
          {
            'sections' => {
              'Locals' => SECTION, 'Riley' => {}, 'Todo' => SECTION,
              'Plans' => SECTION, 'Cards' => SECTION, 'Rules' => SECTION
            },
            'key' => { 'words' => :number },
            'swears' => :list
          }
        end

        def initialize(template = Template.new(PATH, Texts))
          @template = template
        end

        def bulleted
          @template.value('sections').filter_map do |title, body|
            ["## #{title}", body['bullets']] if body['bullets']
          end.to_h
        end

        def sections
          @template.value('sections').keys.map { |title| "## #{title}" }
        end

        def words
          @template.value('key', 'words')
        end

        def swears
          @template.value('swears')
        end
      end
    end
  end
end
