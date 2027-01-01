require_relative 'terminal'
require_relative '../config/layers/stack'
require_relative '../claude/global/lint'
require_relative '../pr/run'

module Eli
  module Output
    class Report
      Lint = Claude::Global::Lint
      PrRun = Pr::Run
      Stack = Config::Layers::Stack

      def initialize(argv, dir, home)
        @argv = argv
        @dir = dir
        @home = home
      end

      def code
        return spec if spec?
        return extra if @argv.size > 1
        return blank if blank?

        [show(check), settings].max
      end

      private

      def spec?
        @argv == %w[global spec]
      end

      def lint
        @lint ||= Lint.new(@home, @dir)
      end

      def blank?
        @argv == ['global'] && lint.blank?
      end

      def blank
        Terminal.nothing(lint.file)
        keys
      end

      def spec
        Terminal.say(lint.spec)
        0
      end

      def extra
        Terminal.warn("usage: eli #{@argv[0] == 'pr' ? 'pr' : 'global [spec]'}")
        1
      end

      def settings
        return Stack.new(@dir, @home).check if @argv[0] == 'pr'

        keys
      end

      def keys
        notes = lint.unknown
        notes.each { |note| Terminal.warn(note) }
        notes.empty? ? 0 : 2
      end

      def show(lines)
        lines.each { |line| Terminal.say(line) }
        lines.empty? ? 0 : 1
      end

      def check
        return PrRun.check(@dir, @home) if @argv[0] == 'pr'

        lint.lines
      end
    end
  end
end
