require_relative '../config/stack'
require_relative '../output/terminal'
require_relative '../schema/template'
require_relative 'kind'
require_relative '../output/order'
require_relative 'md/walk'
require_relative '../kinds/claude/lint'
require_relative '../kinds/claude/shape'
require_relative 'agent/skills'

module Eli
  module Claude
    class Run
      Template = Schema::Template
      include Output
      include Kinds::Claude
      include Config
      Lint = Kinds::Claude::Lint
      Skills = Agent::Skills
      Walk = Md::Walk
      PATH = File.expand_path('../schema/templates/claude.yml', __dir__)

      def initialize(files, dir, home, locals)
        @files = files
        @stack = Stack.new(dir, home)
        @template = Template.new(PATH, Shape)
        @skills = Skills.new(@stack, home)
        @locals = locals
      end

      def wide
        @wide ||= []
      end

      def code
        missing = @files.reject { |file| Walk.present?(file) }
        return absent(missing) if missing.any?

        warn_notes
        @stack.halted? ? 2 : report_lines(lint)
      end

      def findings(pairs)
        readable = pairs.select { |_, file| Walk.open?(file) }
        memo = Order.memo
        found = readable.flat_map { |kind, file| safe(kind, file) }
        found.sort_by { |finding| finding.key(memo) }
      end

      def safe(kind, file)
        found_in(kind, file)
      rescue Wide
        wide << file
        []
      end

      def patterns
        @stack.patterns
      end

      def warn_notes
        @stack.notes.each { |note| Terminal.warn(note) }
      end

      def halted?
        @stack.halted?
      end

      def unknown?
        @stack.unknown?
      end

      private

      def lint
        findings(@files.map { |file| [Kind.of(file), file] }).map(&:to_s)
      end

      def found_in(kind, file)
        case kind
        when :skill, :agent then @skills.findings(kind, file)
        when :claude then Lint.new(file, @template).findings
        when :local, :fork, :plan then @locals.new(file, kind).findings
        end
      end

      def report_lines(lines)
        lines.each { |line| Terminal.say(line) }
        return locked if unreadable.any? || wide.any?
        return 2 if @stack.unknown?

        lines.empty? ? 0 : 1
      end

      def unreadable
        @files.reject { |file| Walk.open?(file) }
      end

      def locked
        unreadable.each { |file| Terminal.warn("#{file} cannot be read") }
        wide.each { |file| Terminal.warn("#{file} is not UTF-8") }
        2
      end

      def absent(files)
        files.each { |file| Terminal.warn("no file #{file}") }
        2
      end
    end
  end
end
