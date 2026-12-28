module Eli
  class Rulebook
    def initialize(argv)
      @name = argv.first
    end

    def code
      return 0 unless @name
      raise Error, unknown unless Local::Lists.known?(@name)

      Local::Lists.rules(@name).each { |line| Terminal.say(line) }
      0
    end

    private

    def unknown
      "unknown rules list #{@name}, use core, fork or local"
    end
  end
end
