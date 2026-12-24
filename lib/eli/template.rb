require 'yaml'

module Eli
  class Template
    DIR = File.expand_path('templates', __dir__)

    def self.exist?(name)
      name.match?(/\A\w+\z/) && File.file?(path(name))
    end

    def self.path(name)
      File.join(DIR, "#{name}.yml")
    end

    def initialize(name, schema = Checks)
      @data = YAML.safe_load(File.read(self.class.path(name)))
      bad = unknown(@data, schema.keys(@data))
      raise Error, "#{name}.yml #{bad}: unknown key" if bad
    end

    def file
      @data.fetch('file')
    end

    def checks
      base = @data.reject { |key, _| key == 'file' }
      defaults = Checks.per_region.keys.to_h { |name| [name, {}] }
      base.merge(defaults) { |_, own, _| own }
    end

    def value(*keys)
      @data.dig(*keys)
    end

    def limit(name, key, value)
      value.merge(override(name)[key] || {})
    end

    private

    def unknown(data, shape, path = nil)
      return unless data.is_a?(Hash) && shape.is_a?(Hash)

      data.map { |key, value| bad(key, value, shape, path) }.compact.first
    end

    def bad(key, value, shape, path)
      where = [path, key].compact.join('.')
      return where unless shape.key?(key)

      unknown(value, shape[key], where)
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
