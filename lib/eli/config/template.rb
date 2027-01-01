require_relative '../output/error'
require_relative 'fault'
require_relative 'template_file'

module Eli
  module Config
    class Template
      Error = Output::Error
      NESTED = %w[regions sections].freeze

      def self.sections(path) = table(TemplateFile.data(path)).keys

      def self.table(data) = Hash.try_convert(data['sections']).to_h

      def initialize(path, rules, user = {}, label = '.eli.yml')
        @name = File.basename(path, '.yml')
        @rules = rules
        @data = read(path)
        check("#{@name}.yml", @data, rules.keys(@data))
        strict(user, label)
      end

      def file
        text = @data['file']
        raise Error, "#{@name}.yml file: wants a text" unless text.is_a?(String)

        text
      end

      def checks
        base = @data.except('file', *('regions' if @open))
        defaults = @rules.per_region.keys.to_h { |name| [name, {}] }
        base.merge(defaults) { |_, own, _| own }
      end

      def text = Yaml.dump(@open ? @data.merge('open' => true) : @data)

      def value(*keys) = @data.dig(*keys)

      def open? = @open

      def own?(name, key) = override(name).key?(key)

      def limit(name, key, value)
        value.merge(override(name)[key] || {})
      end

      private

      def read(path)
        data = TemplateFile.data(path)
        @open = data.delete('open') == true
        fill(data)
      end

      def strict(user, label)
        raise Error, "#{label} #{@name}: wants a map" unless user.is_a?(Hash)

        data = fill(user)
        check(label, data, @rules.keys(data).except('file'), @name)
        @open &&= !user.key?('regions')
        @data = deep(reset?(user) ? @data.except('regions') : @data, data)
      end

      def reset?(user) = user.key?('regions') || user.dig('bullets', 'max')

      def check(label, data, shape, path = nil)
        bad = Fault.new(data, shape, path).text
        raise Error, "#{label} #{bad}" if bad
      end

      def deep(base, own)
        base.merge(own) { |_, old, new| merged(old, new) }
      end

      def merged(old, new)
        old.is_a?(Hash) && new.is_a?(Hash) ? deep(old, new) : new
      end

      def fill(data)
        NESTED.reduce(data) { |own, key| nested(own, key) }
      end

      def nested(data, key)
        return data unless data[key].is_a?(Hash)

        data.merge(key => data[key].transform_values { |v| v.nil? ? {} : v })
      end

      def override(name)
        found = regions.keys.find { |region| region.casecmp?(name.to_s) }
        regions[found] || {}
      end

      def regions
        @data.fetch('regions', {})
      end
    end
  end
end
