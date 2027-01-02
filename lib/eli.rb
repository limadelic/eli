require_relative 'eli/output/error'
require_relative 'eli/config/utf8'
require_relative 'eli/config/disk'
require_relative 'eli/config/layers/stack'
require_relative 'eli/claude/md/walk'
require_relative 'eli/claude/local/files/lint'
require_relative 'eli/claude/local/run'
require_relative 'eli/claude/files'
require_relative 'eli/claude/run'
require_relative 'eli/claude/patterns/word'
require_relative 'eli/claude/patterns/table'
require_relative 'eli/claude/local/rulebook'
require_relative 'eli/output/terminal'
require_relative 'eli/config/sections'
require_relative 'eli/cukes/reader'
require_relative 'eli/cukes/row'
require_relative 'eli/cukes/code'
require_relative 'eli/cukes/long'
require_relative 'eli/cukes/silent'
require_relative 'eli/cukes/twin'
require_relative 'eli/cukes/legible'
require_relative 'eli/cukes/run'
require_relative 'eli/cukes/dsl/run'
require_relative 'eli/langs/run'
require_relative 'eli/output/report'

module Eli
  Sections = Config::Sections
  CukesRun = Cukes::Run
  DslRun = Cukes::Dsl::Run
  LangsRun = Langs::Run

  class CLI
    include Config
    include Claude
    include Patterns
    include Output
    Word = Patterns::Word
    LocalRun = Local::Run
    LocalLint = Local::Files::Lint
    Rulebook = Local::Rulebook
    Report = Output::Report
    Walk = Md::Walk
    LOCAL = Walk::LOCAL
    Stack = Config::Layers::Stack

    USAGE = 'usage: eli global [spec] | pr | local | rules | cukes | dsl | ' \
            'langs | solo | idol | fork | PATH...'

    def initialize(argv, home = Disk.home, dir = Disk.cwd)
      @argv = argv.map { |arg| Utf8.of(arg) }
      @dir = dir && Utf8.of(dir)
      @home = home
    end

    def run
      return flag if flags?

      help? ? help : go
    rescue Error => e
      Terminal.warn(e.message)
      2
    end

    private

    def go
      raise Error, Disk.gone unless @dir

      sub ? sub.new(@argv.drop(1), @dir).code : dispatch
    end

    SUBS = { 'cukes' => CukesRun, 'dsl' => DslRun, 'langs' => LangsRun }.freeze

    def sub = SUBS[@argv[0]]

    def dispatch
      return rules if rules?
      return LocalRun.new(local_argv, @dir, @home).code if local?
      return Report.new(@argv, @dir, @home).code if checks?

      pattern? ? pattern : run_files
    end

    def run_files
      files = Files.new(@argv)
      list = files.list
      return checked(list) if list && files.ruled?

      unrun(files.unrun)
    end

    def checked(list)
      @argv.each { |arg| Terminal.nothing(arg) } if list.empty?
      Run.new(list, @dir, @home, LocalLint).code
    end

    def unrun(words)
      stack = Stack.new(@dir, @home)
      stack.check if words.any? && stack.halted?
      Terminal.warn(USAGE) if words.empty?
      words.each { |word| Terminal.warn(%(eli does not run "#{word}")) }
      1
    end

    def flags?
      @argv.any? { |arg| arg.start_with?('-') }
    end

    def flag
      Terminal.warn('eli has no flags, type eli help')
      1
    end

    def help?
      @argv[0] == 'help'
    end

    def help
      Terminal.say(USAGE)
      0
    end

    def rules? = @argv[0] == 'rules'

    def rules
      return Rulebook.new(@argv.drop(1)).code if @argv.size < 3

      Terminal.warn('usage: eli rules [core|fork|local]')
      1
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
      Table.known?(@argv[0], names)
    end

    def names
      Stack.new(@dir, @home).patterns
    end

    def pattern
      Word.new(@argv[0], @argv.drop(1), @dir, @home).code
    end
  end
end
