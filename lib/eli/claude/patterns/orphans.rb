require_relative '../../config/disk'
require_relative 'index'
require_relative 'pattern'

module Eli
  module Claude
    module Patterns
      class Orphans
        Disk = Config::Disk
        FILE = Index::FILE

        def initialize(folder, rel, skip)
          @folder = folder
          @rel = rel
          @pattern = Pattern.new(rel)
          @skip = skip
        end

        def lines(names)
          paths.reject { |path| names.include?(@pattern.name(path)) }
            .map { |path| "#{@folder} fork/local #{path} has no row" }
        end

        def locked
          return [] if home? || listable? || !Disk.directory?(scope)

          [Disk.dirname(Disk.join(@folder, @rel))]
        end

        private

        def paths
          return [] if home? || !listable?

          Disk.children(scope).sort.select { |path| wanted?(path) }
        end

        def listable?
          Disk.directory?(scope) && Disk.readable?(scope)
        end

        def wanted?(path)
          @pattern.match?(path) && path != FILE &&
            !skipped?(path) && Disk.file?(File.join(scope, path))
        end

        def skipped?(file)
          @skip.any? { |re| re.match?(file) }
        end

        def home?
          @rel.start_with?('~/')
        end

        def scope
          Disk.join(@folder, Disk.dirname(@rel))
        end
      end
    end
  end
end
