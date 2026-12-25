module Eli
  class Rulebook
    def initialize(argv, out: $stdout, err: $stderr)
      @name = argv.first
      @out = out
      @err = err
    end

    def code
      return 0 unless @name
      return unknown unless Local::Lists.known?(@name)

      Local::Lists.rules(@name).each { |line| @out.puts(line) }
      0
    end

    private

    def unknown
      @err.puts("unknown rules list #{@name}, use core, fork or local")
      1
    end
  end
end
