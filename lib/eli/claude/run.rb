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
        lines.each { |line| puts line }
        lines.empty? ? 0 : 1
      end

      private

      def report_missing(missing)
        missing.each { |file| warn "no file #{file}" }
        2
      end
    end
  end
end
