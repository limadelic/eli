require_relative 'eli/output/error'
require_relative 'eli/config/utf8'
require_relative 'eli/config/yaml'
require_relative 'eli/config/values'
require_relative 'eli/pr/git'
require_relative 'eli/pr/run'
require_relative 'eli/pr/branch'
require_relative 'eli/pr/refs'
require_relative 'eli/pr/branches'
require_relative 'eli/pr/rules'
require_relative 'eli/pr/size'
require_relative 'eli/pr/wip'
require_relative 'eli/pr/done'
require_relative 'eli/config/template'
require_relative 'eli/claude/md/region'
require_relative 'eli/claude/md/bullet'
require_relative 'eli/claude/md/link'
require_relative 'eli/claude/md/visible'
require_relative 'eli/claude/md/document'
require_relative 'eli/claude/md/link_scan'
require_relative 'eli/claude/global/rules'
require_relative 'eli/claude/md/limits/lines'
require_relative 'eli/claude/md/limits/bullets'
require_relative 'eli/claude/global/regions'
require_relative 'eli/claude/md/limits/links'
require_relative 'eli/claude/global/lint'
require_relative 'eli/config/keys'
require_relative 'eli/config/layer'
require_relative 'eli/config/stack'
require_relative 'eli/claude/kind'
require_relative 'eli/claude/project/shape'
require_relative 'eli/output/finding'
require_relative 'eli/claude/md/walk'
require_relative 'eli/claude/project/lint'
require_relative 'eli/claude/md/text'
require_relative 'eli/claude/md/blocks/marks'
require_relative 'eli/claude/md/blocks/html'
require_relative 'eli/claude/md/inline'
require_relative 'eli/claude/md/blocks/block'
require_relative 'eli/claude/md/blocks/interrupts'
require_relative 'eli/claude/md/blocks/containers'
require_relative 'eli/claude/md/blocks'
require_relative 'eli/claude/local/row'
require_relative 'eli/claude/local/rows'
require_relative 'eli/claude/local/finding'
require_relative 'eli/claude/local/texts'
require_relative 'eli/claude/local/rules/check'
require_relative 'eli/claude/local/rules/row/keyed'
require_relative 'eli/claude/local/rules/row/keylen'
require_relative 'eli/claude/local/rules/row/dupkey'
require_relative 'eli/claude/local/rules/nodate'
require_relative 'eli/claude/local/key'
require_relative 'eli/claude/local/rules/nohuman'
require_relative 'eli/claude/local/rules/swear'
require_relative 'eli/claude/local/rules/cap'
require_relative 'eli/claude/local/rules/row/linelen'
require_relative 'eli/claude/local/rules/row/bullet'
require_relative 'eli/claude/local/heads'
require_relative 'eli/claude/local/rules/row/index'
require_relative 'eli/claude/local/rules/role'
require_relative 'eli/claude/local/rules/gig'
require_relative 'eli/claude/local/rules/need'
require_relative 'eli/claude/local/rules/order'
require_relative 'eli/claude/local/rules/once'
require_relative 'eli/claude/local/rules/fork'
require_relative 'eli/claude/local/rules/plan/plans'
require_relative 'eli/claude/local/rules/shape'
require_relative 'eli/claude/local/lists'
require_relative 'eli/claude/local/scan'
require_relative 'eli/claude/local/lint'
require_relative 'eli/output/order'
require_relative 'eli/claude/local/run'
require_relative 'eli/claude/project/scan'
require_relative 'eli/claude/skill/shape'
require_relative 'eli/claude/skill/doc'
require_relative 'eli/claude/skill/field'
require_relative 'eli/claude/agent/naming'
require_relative 'eli/claude/skill/skill_name'
require_relative 'eli/claude/skill/front'
require_relative 'eli/claude/skill/refs'
require_relative 'eli/claude/skill/body'
require_relative 'eli/claude/skill/sections'
require_relative 'eli/claude/skill/steps'
require_relative 'eli/claude/skill/table'
require_relative 'eli/claude/skill/chars'
require_relative 'eli/claude/skill/mark'
require_relative 'eli/claude/agent/skills'
require_relative 'eli/claude/files'
require_relative 'eli/claude/run'
require_relative 'eli/claude/patterns/word'
require_relative 'eli/claude/local/rulebook'
require_relative 'eli/output/terminal'

module Eli
  class CLI
    include Config
    include Claude
    include Patterns
    include Output
    Word = Patterns::Word
    Lint = Global::Lint
    LocalRun = Local::Run
    LocalLint = Local::Lint
    Rulebook = Local::Rulebook
    PrRun = Pr::Run
    Walk = Md::Walk
    LOCAL = Walk::LOCAL

    USAGE = 'usage: eli global | pr | local | rules | solo | idol | fork | ' \
            'PATH...'

    def initialize(argv, home = Dir.home, dir = Dir.pwd)
      @argv = argv.map { |arg| Utf8.of(arg) }
      @dir = Utf8.of(dir)
      @home = home
    end

    def run
      help? ? help : dispatch
    rescue Error => e
      Terminal.warn(e.message)
      2
    end

    private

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

    def report
      return extra if @argv.size > 1

      [settings, show(check)].max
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
