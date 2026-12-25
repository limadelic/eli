module Eli
  module Claude
    class Run
      def initialize(files, dir = Dir.pwd)
        @files = files
        @stack = Stack.new(dir)
        @template = Template.new('claude', Shape)
      end

      def code
        missing = @files.reject { |file| File.exist?(file) }
        return report_missing(missing) if missing.any?

        warn_notes
        @stack.halted? ? 2 : report_lines(lint)
      end

      private

      def lint
        hits = @files.flat_map { |file| Lint.new(file, @template).hits }
        hits.sort_by.with_index { |hit, i| [*hit.key, i] }.map(&:to_s)
      end

      def warn_notes
        @stack.notes.each { |note| warn note }
      end

      def report_lines(lines)
        lines.each { |line| puts line }
        return report_unreadable if unreadable.any?
        return 2 if @stack.unknown?

        lines.empty? ? 0 : 1
      end

      def unreadable
        @files.reject { |file| File.readable?(file) }
      end

      def report_unreadable
        unreadable.each { |file| warn "#{file} cannot be read" }
        2
      end

      def report_missing(missing)
        missing.each { |file| warn "no file #{file}" }
        2
      end
    end
  end
end
