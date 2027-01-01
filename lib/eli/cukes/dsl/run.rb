require_relative '../../config/disk'
require_relative '../../output/terminal'
require_relative '../run'
require_relative 'steps'
require_relative 'uses'

module Eli
  module Cukes
    module Dsl
      class Run
        include Config
        include Output
        Command = Cukes::Run
        Broken = Class.new(StandardError)
        REFUSAL = 'eli dsl: only the human adds a step, in a terminal'
        USAGE = 'usage: eli dsl [PATH]'

        def initialize(argv, dir)
          @argv = argv
          @dir = dir
        end

        def code
          return refuse unless Terminal.tty?
          return usage if @argv.size > 1
          return Command.new(@argv, @dir).code unless Disk.exist?(full)

          run
        end

        private

        def path
          @argv.first || 'features'
        end

        def full = Disk.expand(path, @dir)

        def steps = @steps ||= Steps.new(@dir, path)

        def run
          check
          ask_all
        rescue Broken => error
          Terminal.warn(error.message)
          2
        end

        def check
          problem = steps.dsl_problem
          raise Broken, problem if problem
        end

        def refuse
          Terminal.warn(REFUSAL)
          1
        end

        def usage
          Terminal.warn(USAGE)
          1
        end

        def ask_all
          bad = steps.red_findings
          bad.each { |finding| Terminal.say(finding.to_s) }
          ask_news(bad)
        end

        def ask_news(bad)
          found = steps.news.uniq(&:pattern)
          Terminal.say('no new step') if found.empty? && bad.empty?
          found.each_with_index { |hit, i| ask(hit, i) }
          bad.empty? ? 0 : 1
        end

        def ask(hit, i)
          Terminal.say('') if i > 0
          cuked = Uses.new(@dir, steps.folder).of(hit.pattern)
          Terminal.say(head(hit.pattern, cuked))
          show(cuked)
          add(hit.pattern) if Terminal.ask('add it? y/n: ').to_s.chomp == 'y'
        end

        def head(pattern, cuked)
          return "#{pattern} is a new step" if cuked.empty?

          "#{pattern} is a new step, used in #{count(cuked.size)}"
        end

        def count(size)
          "#{size} #{size == 1 ? 'line' : 'lines'}"
        end

        def show(cuked)
          Terminal.say('no cuke uses it') if cuked.empty?
          cuked.first(3).each { |cuke| Terminal.say(cuke.to_s) }
        end

        def add(pattern)
          Disk.append(steps.dsl_file, "#{pattern}\n")
          Terminal.say("#{pattern} is in the DSL")
        rescue SystemCallError => error
          raise Broken, unwritten(error)
        end

        def unwritten(error)
          "#{steps.dsl_path} cannot be written, #{Cause.of(error.errno)}"
        end
      end
    end
  end
end
