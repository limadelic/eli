require_relative '../../config/disk'

module Eli
  module Claude
    module Patterns
      class Scope
        Disk = Config::Disk

        def initialize(folder, rel)
          @folder = folder
          @rel = rel
        end

        def locked
          return [] if home? || listable? || !Disk.directory?(path)

          [Disk.dirname(Disk.join(@folder, @rel))]
        end

        def names
          return [] if home? || !listable?

          Disk.children(path).sort
        end

        def path
          Disk.join(@folder, Disk.dirname(@rel))
        end

        private

        def listable?
          Disk.directory?(path) && Disk.readable?(path)
        end

        def home?
          @rel.start_with?('~/')
        end
      end
    end
  end
end
