module Eli
  class CLI
    LOCAL = %r{(\A|/)CLAUDE\.local(\.[^/]+)?\.md\z}
    USAGE = 'usage: eli global | pr | local | rules'

    def initialize(argv, home = Dir.home)
      @argv = argv.map { |arg| Utf8.of(arg) }
      @dir = Utf8.of(Dir.pwd)
      @home = home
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
      return fork_run if fork?
      return Local::Run.new(local_argv, @dir).code if local?
      return report if checks?

      pattern? ? pattern : run_files
    end

    def fork_run
      Fork::Run.new(@argv.drop(1)).code
    end

    def run_files
      files = Claude::Files.new(@argv).list
      files ? Claude::Run.new(files).code : unrun
    end

    def unrun
      warn(@argv.empty? ? USAGE : %(eli does not run "#{word}"))
      1
    end

    def word
      @argv.find { |arg| Claude::Files.new([arg]).list.nil? }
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

    def fork?
      @argv[0] == 'fork'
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
      %w[pr global].include?(@argv[0])
    end

    def pattern?
      Pattern::Table.known?(@argv[0], names)
    end

    def names
      Settings::Stack.new(@dir, @home).patterns
    end

    def pattern
      Pattern::Word.new(@argv[0], @argv.drop(1), @dir, @home).code
    end

    def report
      show(check)
    end

    def show(lines)
      lines.each { |line| puts line }
      lines.empty? ? 0 : 1
    end

    def check
      @argv[0] == 'pr' ? Pr.check(@dir) : Lint.new(@argv[0]).lines
    end
  end
end
