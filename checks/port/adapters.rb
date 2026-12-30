module RuboCop
  module Cop
    module Eli
      module Adapters
        WILD = /[*?\[{]/
        DOUBLE = 'port %s has two adapters in lib, keep one'
        GLOB = 'port %s has a glob in lib, name one file'

        def self.adapter?(config, file, files)
          matches?(config, file, rest(files) + plain(files).take(1))
        end

        def self.messages(config, file, adapters)
          doubled(config, file, adapters).map { |port| format(DOUBLE, port) } +
            globbed(config, file, adapters).map { |port| format(GLOB, port) }
        end

        def self.doubled(config, file, adapters)
          Hash(adapters).filter_map do |port, files|
            port if extra?(config, file, files)
          end
        end

        def self.globbed(config, file, adapters)
          Hash(adapters).filter_map do |port, files|
            port if glob?(config, file, files)
          end
        end

        def self.extra?(config, file, files)
          matches?(config, file, plain(files).drop(1)) &&
            !matches?(config, file, plain(files).take(1))
        end

        def self.glob?(config, file, files)
          matches?(config, file, globs(files)) &&
            !matches?(config, file, plain(files))
        end

        def self.rest(files)
          Array(files).reject { |entry| entry.start_with?('lib/') }
        end

        def self.lib(files)
          Array(files).select { |entry| entry.start_with?('lib/') }
        end

        def self.plain(files)
          lib(files).reject { |entry| entry.match?(WILD) }
        end

        def self.globs(files)
          lib(files).select { |entry| entry.match?(WILD) }
        end

        def self.matches?(config, file, patterns)
          path = config.path_relative_to_config(file)
          patterns.any? do |pattern|
            File.fnmatch?(pattern, path, File::FNM_PATHNAME)
          end
        end
      end
    end
  end
end
