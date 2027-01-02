require 'date'
require_relative '../../config/yaml'
require_relative '../../config/broken'

module Eli
  module Claude
    module Skill
      class Doc
        include Config
        OPTIONS = { aliases: true, permitted_classes: [Date, Time] }.freeze

        def initialize(body)
          @tree = Yaml.parse(body)
          @pairs = pairs(@tree)
          @data = data(body)
        rescue Broken => error
          @broken = error
        end

        def broken?
          !@broken.nil?
        end

        def broken
          @broken
        end

        def tagged?
          tags.any?
        end

        def tags
          Yaml.tagged(@tree).map do |node|
            [node.start_line + 2, Yaml.written(node.tag)]
          end
        end

        def nested?(id)
          collection?(@data[id])
        end

        def value(id)
          item = @data[id]
          collection?(item) ? '' : item.to_s.strip
        end

        def line(id)
          pair = @pairs.find { |key, _| name(key) == id }
          pair ? pair.first.start_line + 2 : 1
        end

        def field(id)
          pair = @pairs.find { |key, _| name(key) == id }
          pair && [@data[id], pair.last]
        end

        private

        def collection?(item)
          item.is_a?(Hash) || item.is_a?(Array)
        end

        def pairs(doc)
          return [] unless doc && Yaml.mapping?(doc.root)

          @anchors = anchors(doc.root)
          doc.root.children.each_slice(2).to_a
        end

        def anchors(root)
          root.select { |node| node.anchor && !Yaml.alias?(node) }
            .to_h { |node| [node.anchor, node] }
        end

        def name(key)
          key = @anchors.fetch(key.anchor, key) if Yaml.alias?(key)
          key.value if Yaml.scalar?(key)
        end

        def data(body)
          return {} if tagged?

          repeated = Yaml.repeat(@tree)
          raise twice(repeated) if repeated

          found = Yaml.load(body, **OPTIONS)
          found.is_a?(Hash) ? found : {}
        end

        def twice(key)
          text = "key #{key.value} is written two times"
          Broken.new(text, key.start_line + 1)
        end
      end
    end
  end
end
