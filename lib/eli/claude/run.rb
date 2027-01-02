require_relative '../output/terminal'
require_relative '../config/disk'
require_relative 'path'
require_relative 'md/walk'
require_relative 'checker'

module Eli
  module Claude
    class Run
      include Output
      include Config
      Walk = Md::Walk

      def initialize(files, dir, home, locals)
        @files = files
        @checker = Checker.new(dir, home, locals)
      end

      def code
        missing = @files.reject { |path| Walk.present?(path) }
        return absent(missing) if missing.any?

        @checker.warn_notes
        @checker.halted? ? 2 : report_lines(lint)
      end

      private

      def lint
        pairs = @files.map { |path| [Path.file(path), path] }
        @checker.findings(pairs).map(&:to_s)
      end

      def report_lines(lines)
        lines.each { |line| Terminal.say(line) }
        return locked if unreadable.any? || @checker.wide.any?
        return 2 if @checker.unknown?

        lines.empty? ? 0 : 1
      end

      def unreadable
        @files.reject { |path| Walk.open?(path) }
      end

      def locked
        unreadable.each { |path| Terminal.warn(Disk.unread(path, path)) }
        @checker.wide.each { |path| Terminal.warn("#{path} #{Disk.wide}") }
        2
      end

      def absent(paths)
        paths.each { |path| Terminal.warn(gone(path)) }
        2
      end

      def gone(path)
        Disk.absent(path, path)
      end
    end
  end
end
