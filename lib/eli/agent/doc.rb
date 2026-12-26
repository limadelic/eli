require 'date'
require 'psych'

module Eli
  module Agent
    class Doc
      OPTIONS = { aliases: true, permitted_classes: [Date, Time] }.freeze

      def initialize(body)
        @pairs = pairs(body)
        @data = data(body)
      rescue Psych::Exception
        @broken = true
      end

      def broken?
        @broken == true
      end

      def nested?(id)
        collection?(@data[id])
      end

      def value(id)
        item = @data[id]
        collection?(item) ? '' : item.to_s.strip
      end

      def line(id)
        pair = @pairs.find { |key, _| key.value == id }
        pair ? pair.first.start_line + 2 : 1
      end

      def field(id)
        pair = @pairs.find { |key, _| key.value == id }
        pair && [@data[id], pair.last]
      end

      private

      def collection?(item)
        item.is_a?(Hash) || item.is_a?(Array)
      end

      def pairs(body)
        doc = Psych.parse(body)
        return [] unless doc && doc.root.is_a?(Psych::Nodes::Mapping)

        doc.root.children.each_slice(2).to_a
      end

      def data(body)
        found = Psych.safe_load(body, **OPTIONS)
        found.is_a?(Hash) ? found : {}
      end
    end
  end
end
