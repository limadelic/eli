require_relative '../config/layers/stack'
require_relative '../output/terminal'
require_relative '../config/template'
require_relative '../output/order'
require_relative 'md/walk'
require_relative 'project/lint'
require_relative 'project/shape'
require_relative 'agent/skills'

module Eli
  module Claude
    class Checker
      include Output
      include Config
      include Project
      Skills = Agent::Skills
      Stack = Config::Layers::Stack
      Walk = Md::Walk
      PATH = File.expand_path('project/claude.yml', __dir__)

      def initialize(dir, home, locals)
        @stack = Stack.new(dir, home)
        @template = Template.new(PATH, Shape)
        @skills = Skills.new(@stack, home)
        @locals = locals
      end

      def wide
        @wide ||= []
      end

      def findings(pairs)
        readable = pairs.select { |_, path| Walk.open?(path) }
        memo = Order.memo
        found = readable.flat_map { |file, path| safe(file, path) }
        found.sort_by { |finding| finding.key(memo) }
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

      def safe(file, path)
        found_in(file, path)
      rescue Utf16
        wide << path
        []
      end

      def found_in(file, path)
        case file
        when :skill, :agent then @skills.findings(file, path)
        when :claude then Lint.new(path, @template).findings
        else @locals.new(path, file).findings
        end
      end
    end
  end
end
