module Eli
  module Fork
    class Folder
      FILE = /\ACLAUDE\.local\.(.+)\.md\z/

      def initialize(folder)
        @folder = folder
        @index = Index.new(File.join(folder, 'CLAUDE.local.md'))
      end

      def lines
        unrowed + @index.pairs.flat_map { |name, path| rowed(name, path) }
      end

      private

      def rowed(name, path)
        wrong(name, path) + gone(name)
      end

      def unrowed
        files.reject { |file| @index.names.include?(FILE.match(file)[1]) }
          .map { |file| "#{@folder} fork/local #{file} has no row" }
      end

      def files
        Dir.children(@folder).sort.select do |file|
          FILE.match?(file) && File.file?(File.join(@folder, file))
        end
      end

      def wrong(name, path)
        want = right(name)
        return [] if fits?(path, want)

        ["#{@folder} fork/local #{name} is #{path}, not #{want}"]
      end

      def gone(name)
        return [] if File.exist?(right(name))

        ["#{@folder} fork/local has no file CLAUDE.local.#{name}.md"]
      end

      def right(name)
        File.expand_path(File.join(@folder, "CLAUDE.local.#{name}.md"))
      end

      def fits?(path, want)
        return false unless path.start_with?('/')
        return File.expand_path(path) == want unless present?(path, want)

        File.realpath(path) == File.realpath(want)
      end

      def present?(path, want)
        File.exist?(path) && File.exist?(want)
      end
    end
  end
end
