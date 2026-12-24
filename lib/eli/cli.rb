module Eli
  class CLI
    def initialize(argv)
      @argv = argv
    end

    def run
      @argv[0] == 'pr' ? pr : Npm.new(@argv).run
    rescue Error => e
      warn e.message
      2
    end

    private

    def pr
      lines = Pr.check(Dir.pwd)
      lines.each { |line| puts line }
      lines.empty? ? 0 : 1
    end
  end
end
