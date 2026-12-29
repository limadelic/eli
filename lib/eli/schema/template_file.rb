require_relative '../output/error'
require_relative '../config/utf8'
require_relative '../config/yaml'

module Eli
  module Schema
    class TemplateFile
      Error = Output::Error
      include Config
      DIR = File.expand_path('templates', __dir__)

      def self.path(name) = File.join(DIR, "#{name}.yml")

      def self.data(name)
        data = Yaml.load(Utf8.read(path(name)))
        raise Error, "#{name}.yml: wants a map" unless data.is_a?(Hash)

        data
      end
    end
  end
end
