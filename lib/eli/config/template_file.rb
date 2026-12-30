require_relative '../output/error'
require_relative 'disk'
require_relative 'yaml'

module Eli
  module Config
    class TemplateFile
      Error = Output::Error

      def self.data(path)
        data = Yaml.load(Disk.read(path))
        name = File.basename(path)
        raise Error, "#{name}: wants a map" unless data.is_a?(Hash)

        data
      end
    end
  end
end
