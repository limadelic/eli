module Eli
  module Output
    module Terminal
      CONTROL = /[\x00-\x08\x0b-\x1f\x7f]/

      def self.say(text)
        $stdout.puts(show(text))
      end

      def self.warn(text)
        $stderr.puts(show(text))
      end

      def self.tty? = $stdin.tty? && $stdout.tty?

      def self.ask(text)
        $stdout.print(show(text))
        $stdin.gets
      end

      def self.nothing(path)
        warn("nothing to check in #{path}")
      end

      def self.show(text)
        text.gsub(CONTROL) do |char|
          char == "\0" ? '\0' : format('\x%02x', char.ord)
        end
      end
    end
  end
end
