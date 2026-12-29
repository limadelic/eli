require_relative '../ports/utf8'

module Eli
  module Output
    module Terminal
      Utf8 = Ports::Utf8
      def self.say(text)
        $stdout.puts(Utf8.show(text))
      end

      def self.warn(text)
        $stderr.puts(Utf8.show(text))
      end
    end
  end
end
