require_relative '../../config/disk'
require_relative 'folder'
require_relative 'index'
require_relative 'orphans'
require_relative 'template'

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

          template ? unrowed + super : super
        end

        def files
          super.filter_map do |kind, disk, shown|
            [:fork, disk, shown] if kind == :local
          end
        end

        def locked
          (super + unread_index + unlisted).uniq
        end

        private

        def name_lines(name)
          template ? wrong(name) + super : super
        end

        def unrowed
          Orphans.new(@folder, template, skip).lines(names)
        end

        def unread_index
          @index.unread? ? [@index.file] : []
        end

        def unlisted
          template ? Orphans.new(@folder, template, skip).locked : []
        end

        def wrong(name)
          path = @index.path(name)
          want = expected(name)
          return [] if fits?(path, want)

          ["#{@folder} fork/local #{name} is #{path}, not #{want}"]
        end

        def expected(name)
          Disk.expand(disk(template.gsub('{name}', name)))
        end

        def skip
          @rows.reject { |kind, _| kind == :local }
            .map { |_, rel| Template.new(rel).regex }
        end

        def template
          @rows.to_h[:local]
        end

        def fits?(path, want)
          return false unless path.start_with?('/')
          return Disk.expand(path) == want unless present?(path, want)

          Disk.same?(path, want)
        end

        def present?(path, want)
          Disk.exist?(path) && Disk.exist?(want)
        end
      end
    end
  end
end
