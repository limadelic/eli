require_relative '../../config/disk'
require_relative '../../output/terminal'
require_relative 'steps'
require_relative 'uses'

module Eli
  module Cukes
    module Dsl
      class Run
        include Config
        include Output
        REFUSAL = 'eli dsl: only the human adds a step, in a terminal'
        USAGE = 'usage: eli dsl [PATH]'

        def initialize(argv, dir)
          @argv = argv
          @dir = dir
        end

        def code
          return refuse unless Terminal.tty?
          return usage if @argv.size > 1

          ask_all(Steps.new(@dir, path).news.uniq(&:pattern))
        end

        private

        def path
          @argv.first || 'features'
        end

        def refuse
          Terminal.warn(REFUSAL)
          1
        end

        def usage
          Terminal.warn(USAGE)
          1
        end

        def ask_all(found)
          Terminal.say('no new step') if found.empty?
          found.each { |hit| ask(hit) }
          0
        end

        def ask(hit)
          cuked = Uses.new(@dir, path).of(hit.pattern)
          Terminal.say("#{hit.pattern} is a new step, #{cuked.size} lines")
          Terminal.say(cuked.empty? ? 'no cuke uses it' : cuked.first.to_s)
          add(hit.pattern) if Terminal.ask('add it? y/n: ').to_s.chomp == 'y'
        end

        def add(pattern)
          Disk.append(Steps.new(@dir, path).dsl_file, "#{pattern}\n")
          Terminal.say("#{pattern} is in the DSL")
        end
      end
    end
  end
end
