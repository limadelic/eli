require 'json'
require 'pathname'
require 'yaml'

module Eli
  module Settings
    class Config
      FILE = '.eli.yml'
      KEY = 'branches'

      def initialize(dir, home = Dir.home)
        @dir = Pathname.new(dir).expand_path
        @home = Pathname.new(Utf8.of(home))
      end

      def branches
        path = files.select(&:file?).find { |file| key?(file) }
        path ? list(path) : []
      end

      def section(name)
        path = @dir + FILE
        path.file? ? tidy(data(path).fetch(name, {})) : {}
      end

      private

      def tidy(section)
        return {} if section.nil?
        return section unless section.is_a?(Hash) && section.key?('regions')

        regions(section)
      end

      def regions(section)
        value = section['regions']
        return section.except('regions') if value.nil?

        text = value.is_a?(Hash) ? value.transform_keys(&:to_s) : value
        section.merge('regions' => text)
      end

      def files
        up = @dir.ascend.map { |dir| dir + FILE }
        up + [@home.join('.claude', 'skills', FILE)]
      end

      def key?(path)
        data(path).key?(KEY)
      end

      def data(path)
        map = YAML.safe_load(text(path))
        return {} if map.nil?

        map.is_a?(Hash) ? map : invalid(path)
      rescue Psych::Exception
        invalid(path)
      end

      def text(path)
        Utf8.read(path)
      rescue SystemCallError
        raise Error, "#{path.relative_path_from(@dir)} cannot be read"
      end

      def invalid(path)
        raise Error, "#{path.relative_path_from(@dir)}: invalid yaml"
      end

      def list(path)
        value = data(path)[KEY]
        return value if strings?(value)

        where = path.relative_path_from(@dir)
        raise Error, "#{where} #{KEY}: invalid value #{value.to_json}"
      end

      def strings?(value)
        value.is_a?(Array) && value.all? { |item| item.is_a?(String) }
      end
    end
  end
end
