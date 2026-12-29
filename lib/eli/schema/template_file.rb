require 'yaml'
require_relative '../error'
require_relative '../ports/utf8'

module Eli
  module Schema
    class TemplateFile
      Utf8 = Ports::Utf8
      DIR = File.expand_path('templates', __dir__)

      def self.path(name) = File.join(DIR, "#{name}.yml")

      def self.data(name)
        data = YAML.safe_load(Utf8.read(path(name)))
        raise Error, "#{name}.yml: wants a map" unless data.is_a?(Hash)

        data
      end
    end
  end
end
