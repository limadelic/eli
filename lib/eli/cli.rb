module Eli
  class CLI
    def initialize(argv)
      @argv = argv
    end

    def run
      return Local::Run.new(@argv.drop(1)).code if @argv[0] == 'local'

      checks? ? report : Npm.new(@argv).run
    rescue Error => e
      warn e.message
      2
    end

    private

    def checks?
      @argv[0] == 'pr' || (named? && @argv[0] != 'local')
    end

    def named?
      Template.exist?(@argv[0].to_s)
    end

    def report
      lines = check
      lines.each { |line| puts line }
      lines.empty? ? 0 : 1
    end

    def check
      @argv[0] == 'pr' ? Pr.check(Dir.pwd) : Lint.new(@argv[0]).lines
    end
  end
end
