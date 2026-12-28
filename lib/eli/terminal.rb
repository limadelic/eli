require_relative 'utf8'

module Eli
  module Terminal
    def self.say(text)
      $stdout.puts(Utf8.show(text))
    end

    def self.warn(text)
      $stderr.puts(Utf8.show(text))
    end
  end
end
