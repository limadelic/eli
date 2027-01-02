require_relative '../../config/disk'
require_relative 'folder'
require_relative 'index'
require_relative 'mask'
require_relative 'orphans'
require_relative 'scope'

module Eli
  module Claude
    module Patterns
      class Forks < Folder
        Disk = Config::Disk
        FILE = Index::FILE

        def initialize(word, folder, rows, home)
          super
          @index = Index.new(File.join(folder, FILE))
        end

        def names
          @index.names
        end

        def lines
          return [] if @index.unread?

          local ? unrowed + super : super
        end

        def files
          super.filter_map do |file, disk, shown|
            [:fork, disk, shown] if file == :local
          end
        end

        def locked
          (super + unread_index + unlisted).uniq
        end

        private

        def name_lines(name)
          local ? wrong(name) + super : super
        end

        def unrowed
          Orphans.new(@folder, local, skip).lines(names)
        end

        def unread_index
          @index.unread? ? [@index.file] : []
        end

        def unlisted
          local ? Scope.new(@folder, local).locked : []
        end

        def wrong(name)
          path = @index.path(name)
          want = expected(name)
          return [] if fits?(path, want)

          ["#{@folder} fork/local #{name} is #{path}, not #{want}"]
        end

        def expected(name)
          Disk.expand(disk(local.gsub('{name}', name)))
        end

        def skip
          @rows.reject { |file, _| file == :local }
            .map { |_, rel| Mask.new(rel).regex }
        end

        def local
          @rows.to_h[:local]
        end

        def fits?(path, want)
          return false unless path.start_with?('/')
          return Disk.same?(path, want) if present?(path, want)

          Disk.basename(path) == Disk.basename(want) && same_folder?(path, want)
        end

        def same_folder?(path, want)
          Disk.real(Disk.dirname(path)) == Disk.real(Disk.dirname(want))
        end

        def present?(path, want)
          Disk.exist?(path) && Disk.exist?(want)
        end
      end
    end
  end
end
