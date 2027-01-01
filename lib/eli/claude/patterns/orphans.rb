require_relative '../../config/disk'
require_relative 'index'
require_relative 'mask'
require_relative 'scope'

module Eli
  module Claude
    module Patterns
      class Orphans
        Disk = Config::Disk
        FILE = Index::FILE

        def initialize(folder, rel, skip)
          @folder = folder
          @mask = Mask.new(rel)
          @scope = Scope.new(folder, rel)
          @skip = skip
        end

        def lines(names)
          paths.reject { |path| names.include?(@mask.name(path)) }
            .map { |path| "#{@folder} fork/local #{path} has no row" }
        end

        private

        def paths
          @scope.names.select { |path| wanted?(path) }
        end

        def wanted?(path)
          @mask.match?(path) && path != FILE &&
            !skipped?(path) && Disk.file?(File.join(@scope.path, path))
        end

        def skipped?(path)
          @skip.any? { |re| re.match?(path) }
        end
      end
    end
  end
end
