module Eli
  module Pattern
    class Word
      def initialize(word, folders)
        @usage = Usage.new(word, folders)
        @rows = Table.of(word)
        @folders = folders.map { |folder| Folder.new(word, folder, @rows) }
        @run = Claude::Run.new([])
      end

      def code
        bad = @usage.lines
        return refuse(bad) if bad.any?

        @run.warn_notes
        return 2 if @run.halted?

        report(lines)
      end

      def lines
        missing + hits
      end

      private

      def refuse(bad)
        bad.each { |line| warn line }
        1
      end

      def report(found)
        found.each { |line| puts line }
        locked.each { |path| warn "#{path} cannot be read" }
        return 2 if locked.any? || @run.unknown?

        found.empty? ? 0 : 1
      end

      def missing
        @folders.flat_map(&:lines)
      end

      def hits
        @run.hits(@folders.flat_map(&:files)).map(&:to_s)
      end

      def locked
        @folders.flat_map(&:locked)
      end
    end
  end
end
