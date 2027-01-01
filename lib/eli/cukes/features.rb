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
        raise Error, "#{top} cannot be read" unless open?(full(top))

        children(top).flat_map { |child| entry(child) }
      end

      private

      def full(file)
        Disk.expand(file, @dir)
      end

      def open?(dir)
        Disk.readable?(dir) && Disk.executable?(dir)
      end

      def children(dir)
        Disk.children(full(dir)).sort.map do |name|
          "#{dir.sub(%r{/+\z}, '')}/#{Utf8.of(name)}"
        end
      end

      def entry(file)
        return [] if skipped?(file) || Disk.symlink?(full(file))
        return files(file) if Disk.directory?(full(file))

        file.end_with?('.feature') ? [file] : []
      end

      def skipped?(file)
        name = Disk.basename(file)
        name.start_with?('.') || SKIPPED.include?(name)
      end
    end
  end
end
