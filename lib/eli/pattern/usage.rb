module Eli
  module Pattern
    class Usage
      def initialize(word, folders)
        @word = word
        @folders = folders
      end

      def lines
        return ["usage: #{@word} needs a folder"] if @folders.empty?

        bad = notdirs
        bad.any? ? bad : unnamed
      end

      private

      def notdirs
        @folders.reject { |folder| File.directory?(folder) }
          .map { |folder| "usage: #{folder} is not a folder" }
      end

      def unnamed
        @folders.select { |folder| File.expand_path(folder) == '/' }
          .map { "usage: #{@word} needs a named folder" }
      end
    end
  end
end
