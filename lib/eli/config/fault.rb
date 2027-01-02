module Eli
  module Config
    class Fault
      WORDS = {
        number: 'a number', text: 'a text',
        bool: 'true or false', list: 'a list'
      }

      def initialize(data, shape, path = nil)
        @data = data
        @shape = shape
        @path = path
      end

      def text = wrong(@data, @shape, @path)

      private

      def wrong(data, shape, path = nil)
        data.map { |key, value| bad(key, value, shape, path) }.compact.first
      end

      def bad(key, value, shape, path)
        where = [path, label(key)].compact.join('.')
        kind = shape.fetch(key) { return "#{where}: unknown key" }
        return "#{where}: wants #{word(kind)}" unless ok?(value, kind)

        wrong(value, kind, where) if kind.is_a?(Hash)
      end

      def label(key)
        key.to_s.empty? ? '""' : key.to_s
      end

      def ok?(value, kind)
        case kind
        when Hash then value.is_a?(Hash)
        when String then value == kind
        else scalar?(value, kind)
        end
      end

      def scalar?(value, kind)
        return value.is_a?(Integer) && value >= 0 if kind == :number
        return value.is_a?(String) if kind == :text
        return [true, false].include?(value) if kind == :bool

        value.is_a?(Array)
      end

      def word(kind)
        return 'a map' if kind.is_a?(Hash)
        return kind if kind.is_a?(String)

        WORDS.fetch(kind)
      end
    end
  end
end
