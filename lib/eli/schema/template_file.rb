require_relative '../output/error'
require_relative '../config/utf8'
require_relative '../config/yaml'

module Eli
  module Schema
    class TemplateFile
      Error = Output::Error
      include Config

      def self.data(path)
        data = Yaml.load(Utf8.read(path))
        name = File.basename(path)
        raise Error, "#{name}: wants a map" unless data.is_a?(Hash)

        data
      end
    end
  end
end
