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
  end
end
