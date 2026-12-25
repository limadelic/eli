module Eli
  class CLI
    LOCAL = %r{(\A|/)CLAUDE\.local(\.[^/]+)?\.md\z}
    USAGE = 'usage: eli global | pr | local | rules'

    def initialize(argv)
      @argv = argv.map { |arg| Utf8.of(arg) }
      @dir = Utf8.of(Dir.pwd)
    end

    def run
      help? ? help : dispatch
    rescue Error => e
      warn e.message
      2
    end

    private

    def dispatch
      return Rulebook.new(@argv.drop(1)).code if rules?
      return Local::Run.new(local_argv, @dir).code if local?

      files = Claude::Files.new(@argv, @dir).list
      return Claude::Run.new(files).code if files

      checks? ? report : Npm.new(@argv).run
    end

    def help?
      @argv[0] == 'help'
    end

    def help
      puts USAGE
      0
    end

    def rules?
      @argv[0] == 'rules'
    end

    def local?
      @argv[0] == 'local' || local_files?
    end

    def local_argv
      @argv[0] == 'local' ? @argv.drop(1) : @argv
    end

    def local_files?
      @argv.any? && @argv.all? { |arg| arg.match?(LOCAL) }
    end

    def checks?
      @argv[0] == 'pr' || (named? && @argv[0] != 'local')
    end

    def named?
      @argv[0] != 'claude' && Template.exist?(@argv[0].to_s)
    end

    def report
      lines = check
      lines.each { |line| puts line }
      lines.empty? ? 0 : 1
    end

    def check
      @argv[0] == 'pr' ? Pr.check(@dir) : Lint.new(@argv[0]).lines
    end
  end
end
