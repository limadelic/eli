module Eli
  module Claude
    class Run
      def initialize(files, dir = Dir.pwd, home = Dir.home)
        @files = files
        @stack = Settings::Stack.new(dir, home)
        @template = Template.new('claude', Shape)
        @skills = Skills.new(@stack, home)
      end

      def code
        missing = @files.reject { |file| File.exist?(file) }
        return absent(missing) if missing.any?

        warn_notes
        @stack.halted? ? 2 : report_lines(lint)
      end

      def hits(pairs)
        readable = pairs.select { |_, file| Local::Walk.open?(file) }
        readable.flat_map { |kind, file| hits_of(kind, file) }.sort_by(&:key)
      end

      def patterns
        @stack.patterns
      end

      def warn_notes
        @stack.notes.each { |note| warn note }
      end

      def halted?
        @stack.halted?
      end

      def unknown?
        @stack.unknown?
      end

      private

      def lint
        hits(@files.map { |file| [Kind.of(file), file] }).map(&:to_s)
      end

      def hits_of(kind, file)
        case kind
        when :skill, :agent then @skills.hits(file)
        when :claude then Lint.new(file, @template).hits
        when :local, :fork then Local::Lint.new(file, kind).hits
        end
      end

      def report_lines(lines)
        lines.each { |line| puts line }
        return locked if unreadable.any?
        return 2 if @stack.unknown?

        lines.empty? ? 0 : 1
      end

      def unreadable
        @files.reject { |file| Local::Walk.open?(file) }
      end

      def locked
        unreadable.each { |file| warn "#{file} cannot be read" }
        2
      end

      def absent(files)
        files.each { |file| warn "no file #{file}" }
        2
      end
    end
  end
end
