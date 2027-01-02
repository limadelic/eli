require_relative '../../config/disk'

module Eli
  module Cukes
    module Dsl
      class Files
        include Config

        def initialize(dir)
          @dir = dir
          @wide = []
          @unread = []
        end

        def wide = @wide

        def unread = @unread

        def walk(dir, ext)
          return [] unless Disk.directory?(full(dir))

          Disk.children(full(dir)).sort.flat_map { |name| each(dir, name, ext) }
        rescue SystemCallError
          keep(@unread, dir)
          []
        end

        def read(file)
          Disk.read(full(file))
        rescue Utf16
          keep(@wide, file)
        rescue SystemCallError
          keep(@unread, file)
        end

        def full(file)
          Disk.expand(file, @dir)
        end

        private

        def keep(list, file)
          list << file
          nil
        end

        def each(dir, name, ext)
          entry("#{dir.sub(%r{/+\z}, '')}/#{name}", ext)
        end

        def entry(file, ext)
          return walk(file, ext) if real_folder?(file)
          return [] if Disk.directory?(full(file))

          file.end_with?(ext) ? [file] : []
        end

        def real_folder?(file)
          Disk.directory?(full(file)) && !Disk.symlink?(full(file))
        end
      end
    end
  end
end
