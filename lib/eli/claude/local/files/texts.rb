require_relative '../../../config/template'

module Eli
  module Claude
    module Local
      module Files
        class Texts
          Template = Config::Template
          PATH = File.expand_path('../local.yml', __dir__)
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

          def self.for(stack)
            new(local: stack.local)
          end

          def initialize(
            template = Template.new(PATH, Texts), local: {}, hide: []
          )
            @template = template
            @local = local
            @hide = hide
          end

          def hiding(titles)
            self.class.new(@template, local: @local, hide: titles)
          end

          def limits(title, bullets)
            bullets.merge(@local.fetch(title, {}))
          end

          def bulleted
            @template.value('sections').filter_map do |title, body|
              next unless body['bullets'] && shown?(title)

              ["## #{title}", limits(title, body['bullets'])]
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

          private

          def shown?(title)
            !@hide.include?("## #{title}")
          end
        end
      end
    end
  end
end
