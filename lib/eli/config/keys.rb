require 'json'

module Eli
  module Config
    module Keys
      MARKS = ['-', '*', '+'].freeze
      KINDS = {
        'sections' => :number, 'steps' => :number, 'step' => :number,
        'bullet' => :mark, 'branches' => :names, 'global' => :map,
        'local' => :map
      }.freeze

      def self.unknown(map)
        map.keys.reject { |key| KINDS.key?(key) || key == 'patterns' }
      end

      def self.invalid(map)
        map.select do |key, value|
          KINDS.key?(key) && !valid?(KINDS[key], value)
        end
      end

      def self.json(value)
        JSON.generate(plain(value))
      end

      def self.valid?(kind, value)
        return value.is_a?(Integer) && value >= 0 if kind == :number
        return MARKS.include?(value) if kind == :mark
        return value.is_a?(Array) && value.all?(String) if kind == :names

        value.nil? || value.is_a?(Hash)
      end

      def self.plain(value)
        return whole(value) if value.is_a?(Float)
        return value.map { |item| plain(item) } if value.is_a?(Array)

        return value unless value.is_a?(Hash)

        value.transform_values { |item| plain(item) }
      end

      def self.whole(value)
        return nil unless value.finite?

        value == value.to_i ? value.to_i : value
      end
    end
  end
end
