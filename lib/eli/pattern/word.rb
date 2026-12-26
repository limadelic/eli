module Eli
  module Pattern
    class Word
      def initialize(word, folders)
        @word = word
        @folders = folders
        @rows = Table.of(word)
      end

      def lines
        @folders.flat_map { |folder| Folder.new(@word, folder, @rows).lines }
      end
    end
  end
end
