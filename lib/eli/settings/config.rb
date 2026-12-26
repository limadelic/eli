require 'json'
require 'pathname'

module Eli
  module Settings
    class Config
      FILE = '.eli.yml'
      KEY = 'branches'

      def initialize(dir, home = Dir.home, cwd = dir)
        @dir = Pathname.new(dir).expand_path
        @home = Pathname.new(Utf8.of(home))
        @cwd = Pathname.new(cwd).expand_path
      end

      def label
        Layer.label(@dir + FILE, @cwd, @home)
      end

      def branches
        path = files.find { |file| Layer.present?(file) && key?(file) }
        path ? list(path) : []
      end

      def section(name)
        path = @dir + FILE
        Layer.present?(path) ? tidy(data(path).fetch(name, {})) : {}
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
        layer = Layer.new(path, @cwd, @home)
        raise Error, layer.notes.join("\n") unless layer.ok?

        layer.map
      end

      def list(path)
        value = data(path)[KEY]
        return value if strings?(value)

        where = Layer.label(path, @cwd, @home)
        raise Error, "#{where} #{KEY}: invalid value #{value.to_json}"
      end

      def strings?(value)
        value.is_a?(Array) && value.all? { |item| item.is_a?(String) }
      end
    end
  end
end
