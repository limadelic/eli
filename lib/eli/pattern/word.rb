module Eli
  module Pattern
    class Word
      def initialize(word, folders, dir = Dir.pwd, home = Dir.home)
        @run = Claude::Run.new([], dir, home)
        @usage = Usage.new(word, folders)
        rows = Table.of(word, @run.patterns)
        klass = word == 'fork' ? Fork::Folder : Folder
        @folders = folders.map { |folder| klass.new(word, folder, rows, home) }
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
        bad.each { |line| warn Utf8.show(line) }
        1
      end

      def report(found)
        found.each { |line| puts Utf8.show(line) }
        locked.each { |path| warn Utf8.show("#{path} cannot be read") }
        return 2 if locked.any? || @run.unknown?

        found.empty? ? 0 : 1
      end

      def missing
        @folders.flat_map(&:lines)
      end

      def hits
        pairs = @folders.flat_map(&:files)
        names = pairs.to_h { |_, disk, label| [disk, label] }
        @run.hits(pairs).map { |hit| hit.labeled(names.fetch(hit.file)).to_s }
      end

      def locked
        @folders.flat_map(&:locked)
      end
    end
  end
end
