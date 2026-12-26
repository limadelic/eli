module Eli
  module Pattern
    class Word
      def initialize(word, folders)
        @word = word
        @rows = Table.of(word)
        @folders = folders.map { |folder| Folder.new(word, folder, @rows) }
      end

      def lines
        missing + hits
      end

      private

      def missing
        @folders.flat_map(&:lines)
      end

      def hits
        Claude::Run.new([]).hits(@folders.flat_map(&:files)).map(&:to_s)
      end
    end
  end
end
