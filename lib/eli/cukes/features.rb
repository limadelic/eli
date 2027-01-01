require_relative '../config/disk'
require_relative '../output/error'

module Eli
  module Cukes
    class Features
      include Config
      include Output
      SKIPPED = %w[node_modules vendor tmp].freeze

      def initialize(dir)
        @dir = dir
      end

      def files(top)
        return [top] if Disk.file?(full(top))
        raise Error, unread(top) unless open?(full(top))

        children(top).flat_map { |child| entry(child) }
      end

      private

      def full(file)
        Disk.expand(file, @dir)
      end

      def unread(top)
        Disk.unread(top, full(top))
      end

      def open?(dir)
        Disk.readable?(dir) && Disk.executable?(dir)
      end

      def children(dir)
        Disk.children(full(dir)).sort.map do |name|
          "#{dir.sub(%r{/+\z}, '')}/#{name}"
        end
      end

      def entry(file)
        return [] if skipped?(file) || live?(file)
        return [file] if Disk.unnamed?(full(file))
        return folder(file) if Disk.directory?(full(file))

        file.end_with?('.feature') ? [file] : []
      end

      def folder(dir)
        open?(full(dir)) ? files(dir) : [dir]
      end

      def live?(file)
        Disk.symlink?(full(file)) && Disk.exist?(full(file))
      end

      def skipped?(file)
        name = Disk.basename(file)
        name.start_with?('.') || SKIPPED.include?(name)
      end
    end
  end
end
