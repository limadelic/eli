require_relative 'eli/output/error'
require_relative 'eli/config/utf8'
require_relative 'eli/config/disk'
require_relative 'eli/pr/run'
require_relative 'eli/claude/global/lint'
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
require_relative 'eli/langs/run'

module Eli
  Sections = Config::Sections
  CukesRun = Cukes::Run
  LangsRun = Langs::Run

  class CLI
    include Config
    include Claude
    include Patterns
    include Output
    Word = Patterns::Word
    Lint = Global::Lint
    LocalRun = Local::Run
    LocalLint = Local::Files::Lint
    Rulebook = Local::Rulebook
    PrRun = Pr::Run
    Walk = Md::Walk
    LOCAL = Walk::LOCAL
    Stack = Config::Layers::Stack

    USAGE = 'usage: eli global [spec] | pr | local | rules | cukes | langs | ' \
            'solo | idol | fork | PATH...'

    def initialize(argv, home = Disk.home, dir = Disk.cwd)
      @argv = argv.map { |arg| Utf8.of(arg) }
      @dir = Utf8.of(dir)
      @home = home
    end

    def run
      return sub.new(@argv.drop(1), @dir).code if sub

      help? ? help : dispatch
    rescue Error => e
      Terminal.warn(e.message)
      2
    end

    private

    def sub = { 'cukes' => CukesRun, 'langs' => LangsRun }[@argv[0]]

    def dispatch
      return Rulebook.new(@argv.drop(1)).code if rules?
      return LocalRun.new(local_argv, @dir, @home).code if local?
      return report if checks?

      pattern? ? pattern : run_files
    end

    def run_files
      files = Files.new(@argv)
      list = files.list
      return Run.new(list, @dir, @home, LocalLint).code if list && files.ruled?

      unrun(files.unrun)
    end

    def unrun(words)
      Terminal.warn(USAGE) if words.empty?
      words.each { |word| Terminal.warn(%(eli does not run "#{word}")) }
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
      Table.known?(@argv[0], Stack.new(@dir, @home).patterns)
    end

    def pattern
      Word.new(@argv[0], @argv.drop(1), @dir, @home).code
    end

    def report
      return spec if spec?
      return extra if @argv.size > 1

      [settings, show(check)].max
    end

    def spec? = @argv == %w[global spec]

    def spec
      Terminal.say(Lint.new(@home, @dir).spec)
      0
    end

    def extra
      noun = @argv[0] == 'pr' ? 'word' : 'path'
      Terminal.warn("usage: #{@argv[0]} takes no #{noun}")
      1
    end

    def settings
      @argv[0] == 'pr' ? Stack.new(@dir, @home).check : 0
    end

    def show(lines)
      lines.each { |line| Terminal.say(line) }
      lines.empty? ? 0 : 1
    end

    def check
      return PrRun.check(@dir, @home) if @argv[0] == 'pr'

      Lint.new(@home, @dir).lines
    end
  end
end
