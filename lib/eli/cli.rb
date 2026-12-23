module Eli
  class CLI
    def initialize(argv)
      @argv = argv
    end

    def run
      puts Rules.lines(@argv[1])
      0
    end
  end
end
