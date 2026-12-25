module Eli
  module Claude
    class Run
      def initialize(files)
        @files = files
        @template = Template.new('claude', Shape)
      end

      def code
        missing = @files.reject { |file| File.exist?(file) }
        return report_missing(missing) if missing.any?

        lines = @files.sort.flat_map { |file| Lint.new(file, @template).lines }
        report_lines(lines)
      end

      private

      def report_lines(lines)
        lines.each { |line| puts line }
        return report_unreadable if unreadable.any?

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
