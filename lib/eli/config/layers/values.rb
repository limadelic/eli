require 'json'
require 'pathname'
require_relative '../disk'
require_relative '../utf8'
require_relative '../../output/error'
require_relative 'layer'
require_relative 'unknown'

module Eli
  module Config
    module Layers
      class Values
        Error = Output::Error
        FILE = '.eli.yml'
        KEY = 'branches'

        def initialize(dir, home, cwd = dir)
          @dir = Disk.expand(dir)
          @home = Utf8.of(home)
          @cwd = Disk.expand(cwd)
        end

        def label
          Layer.label(Disk.join(@dir, FILE), @cwd, @home)
        end

        def branches
          path = files.find { |file| Layer.present?(file) && key?(file) }
          path ? list(path) : []
        end

        def section(name)
          path = in_dir(@dir)
          Layer.present?(path) ? tidy(data(path).fetch(name, {})) : {}
        end

        def unknown
          path = in_dir(@dir)
          Layer.present?(path) ? Unknown.of(checked(path)) : []
        end

        private

        def tidy(section)
          return {} if section.nil?
          return section unless section.is_a?(Hash)

          regions(section)
        end

        def regions(section)
          value = section['regions']
          return section.except('regions') if value.nil?

          text = value.is_a?(Hash) ? value.transform_keys(&:to_s) : value
          section.merge('regions' => text)
        end

        def files
          up = Disk.ascend(@dir).map { |dir| in_dir(dir) }
          up + [in_dir(Disk.join(@home, '.claude', 'skills'))]
        end

        def in_dir(dir)
          Pathname.new(Disk.join(dir, FILE))
        end

        def key?(path)
          data(path).key?(KEY)
        end

        def data(path)
          checked(path).map
        end

        def checked(path)
          layer = Layer.new(path, @cwd, @home)
          raise Error, layer.notes.join("\n") unless layer.ok?

          layer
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
end
