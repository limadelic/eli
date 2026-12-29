require_relative '../config/stack'
require_relative '../output/terminal'
require_relative '../config/template'
require_relative 'path'
require_relative '../output/order'
require_relative 'md/walk'
require_relative 'project/lint'
require_relative 'project/shape'
require_relative 'agent/skills'

module Eli
  module Claude
    class Run
      Template = Config::Template
      include Output
      include Config
      Lint = Project::Lint
      Shape = Project::Shape
      Skills = Agent::Skills
      Walk = Md::Walk
      PATH = File.expand_path('project/claude.yml', __dir__)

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
        readable = pairs.select { |_, path| Walk.open?(path) }
        memo = Order.memo
        found = readable.flat_map { |file, path| safe(file, path) }
        found.sort_by { |finding| finding.key(memo) }
      end

      def safe(file, path)
        found_in(file, path)
      rescue Wide
        wide << path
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
        findings(@files.map { |path| [Path.file(path), path] }).map(&:to_s)
      end

      def found_in(file, path)
        case file
        when :skill, :agent then @skills.findings(file, path)
        when :claude then Lint.new(path, @template).findings
        when :local, :fork, :plan then @locals.new(path, file).findings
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
