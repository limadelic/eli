module Eli
  module Claude
    class Run
      attr_reader :wide

      def initialize(files, dir = Dir.pwd, home = Dir.home)
        @files = files
        @stack = Settings::Stack.new(dir, home)
        @template = Template.new('claude', Shape)
        @skills = Skills.new(@stack, home)
        @wide = []
      end

      def code
        missing = @files.reject { |file| Local::Walk.present?(file) }
        return absent(missing) if missing.any?

        warn_notes
        @stack.halted? ? 2 : report_lines(lint)
      end

      def hits(pairs)
        readable = pairs.select { |_, file| Local::Walk.open?(file) }
        memo = Local::Order.memo
        found = readable.flat_map { |kind, file| safe(kind, file) }
        found.sort_by { |hit| hit.key(memo) }
      end

      def safe(kind, file)
        hits_of(kind, file)
      rescue Wide
        @wide << file
        []
      end

      def patterns
        @stack.patterns
      end

      def warn_notes
        @stack.notes.each { |note| warn Utf8.show(note) }
      end

      def halted?
        @stack.halted?
      end

      def unknown?
        @stack.unknown?
      end

      private

      def lint
        pairs = @files.map { |file| [Kind.of(file), file] }
        hits(pairs.reject { |kind, _| kind == :plan }).map(&:to_s)
      end

      def hits_of(kind, file)
        case kind
        when :skill, :agent then @skills.hits(kind, file)
        when :claude then Lint.new(file, @template).hits
        when :local, :fork then Local::Lint.new(file, kind).hits
        end
      end

      def report_lines(lines)
        lines.each { |line| puts Utf8.show(line) }
        return locked if unreadable.any? || wide.any?
        return 2 if @stack.unknown?

        lines.empty? ? 0 : 1
      end

      def unreadable
        @files.reject { |file| Local::Walk.open?(file) }
      end

      def locked
        unreadable.each { |file| warn Utf8.show("#{file} cannot be read") }
        wide.each { |file| warn Utf8.show("#{file} is not UTF-8") }
        2
      end

      def absent(files)
        files.each { |file| warn Utf8.show("no file #{file}") }
        2
      end
    end
  end
end
