module Eli
  module Fork
    class Orphans
      def initialize(folder, rel, skip)
        @folder = folder
        @rel = rel
        @template = Pattern::Template.new(rel)
        @skip = skip
      end

      def lines(names)
        files.reject { |file| names.include?(@template.name(file)) }
          .map { |file| "#{@folder} fork/local #{file} has no row" }
      end

      def locked
        return [] if home? || listable? || !File.directory?(scope)

        [File.dirname(File.join(@folder, @rel))]
      end

      private

      def files
        return [] if home? || !listable?

        Dir.children(scope).sort.select { |file| wanted?(file) }
      end

      def listable?
        File.directory?(scope) && File.readable?(scope)
      end

      def wanted?(file)
        @template.match?(file) && file != Index::FILE &&
          !skipped?(file) && File.file?(File.join(scope, file))
      end

      def skipped?(file)
        @skip.any? { |re| re.match?(file) }
      end

      def home?
        @rel.start_with?('~/')
      end

      def scope
        File.join(@folder, File.dirname(@rel))
      end
    end
  end
end
