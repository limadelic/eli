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

    def initialize(name)
      @data = YAML.safe_load(File.read(self.class.path(name)))
    end

    def file
      @data.fetch('file')
    end

    def checks
      @data.reject { |key, _| key == 'file' }
    end

    def value(*keys)
      @data.dig(*keys)
    end

    def limit(name, key, value)
      value.merge(override(name)[key] || {})
    end

    private

    def override(name)
      found = regions.keys.find { |region| region.casecmp?(name.to_s) }
      regions[found] || {}
    end

    def regions
      @data.fetch('regions', {})
    end
  end
end
