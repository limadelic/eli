require_relative '../output/error'
require_relative 'template_file'

module Eli
  module Config
    class Template
      Error = Output::Error
      NESTED = %w[regions sections].freeze
      WORDS = {
        number: 'a number', text: 'a text',
        bool: 'true or false', list: 'a list'
      }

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
        bad = wrong(data, shape, path)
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
