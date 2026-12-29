require_relative '../output/error'
require_relative 'utf8'
require_relative 'yaml'

module Eli
  module Config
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
