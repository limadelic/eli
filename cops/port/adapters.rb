module RuboCop
  module Cop
    module Eli
      module Adapters
        def self.adapter?(config, file, files)
          lib, rest = split(files)
          matches?(config, file, rest + lib.take(1))
        end

        def self.doubled(config, file, adapters)
          Hash(adapters).slice(*Ports::TABLE.keys).filter_map do |port, files|
            port if extra?(config, file, files)
          end
        end

        def self.extra?(config, file, files)
          lib = split(files).first
          matches?(config, file, lib.drop(1)) &&
            !matches?(config, file, lib.take(1))
        end

        def self.split(files)
          Array(files).partition { |glob| glob.start_with?('lib/') }
        end

        def self.matches?(config, file, globs)
          path = config.path_relative_to_config(file)
          globs.any? { |glob| File.fnmatch?(glob, path, File::FNM_PATHNAME) }
        end
      end
    end
  end
end
