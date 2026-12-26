module Eli
  module Pattern
    class Folder
      def initialize(word, folder, rows)
        @word = word
        @folder = folder
        @name = name_of(folder)
        @rows = rows
      end

      def lines
        missing.map do |kind, path|
          "#{@folder} #{@word}/#{kind} has no file #{path}"
        end
      end

      private

      def name_of(folder)
        path = File.expand_path(folder)
        path == '/' ? '' : File.basename(path)
      end

      def missing
        paths.reject { |_, path| File.exist?(File.join(@folder, path)) }
      end

      def paths
        @rows.map { |kind, path| [kind, path.gsub('{name}') { @name }] }
      end
    end
  end
end
