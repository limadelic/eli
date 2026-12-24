module Eli
  class CLI
    def initialize(argv)
      @argv = argv
    end

    def run
      ruby? ? report : Npm.new(@argv).run
    rescue Error => e
      warn e.message
      2
    end

    private

    def ruby?
      %w[pr global].include?(@argv[0])
    end

    def report
      lines = check
      lines.each { |line| puts line }
      lines.empty? ? 0 : 1
    end

    def check
      @argv[0] == 'pr' ? Pr.check(Dir.pwd) : Global.check
    end
  end
end
