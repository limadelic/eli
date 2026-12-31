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

        [settings, show(check)].max
      end

      private

      def spec?
        @argv == %w[global spec]
      end

      def spec
        Terminal.say(Lint.new(@home, @dir).spec)
        0
      end

      def extra
        noun = @argv[0] == 'pr' ? 'word' : 'path'
        Terminal.warn("usage: #{@argv[0]} takes no #{noun}")
        1
      end

      def settings
        @argv[0] == 'pr' ? Stack.new(@dir, @home).check : 0
      end

      def show(lines)
        lines.each { |line| Terminal.say(line) }
        lines.empty? ? 0 : 1
      end

      def check
        return PrRun.check(@dir, @home) if @argv[0] == 'pr'

        Lint.new(@home, @dir).lines
      end
    end
  end
end
