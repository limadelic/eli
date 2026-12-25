module Eli
  class Rulebook
    def initialize(argv, out: $stdout)
      @name = argv.first
      @out = out
    end

    def code
      return 0 unless @name
      raise Error, unknown unless Local::Lists.known?(@name)

      Local::Lists.rules(@name).each { |line| @out.puts(line) }
      0
    end

    private

    def unknown
      "unknown rules list #{@name}, use core, fork or local"
    end
  end
end
