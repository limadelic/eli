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
          found.each_with_index { |hit, i| ask(hit, i) }
          0
        end

        def ask(hit, i)
          Terminal.say('') if i > 0
          cuked = Uses.new(@dir, path).of(hit.pattern)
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
          Disk.append(Steps.new(@dir, path).dsl_file, "#{pattern}\n")
          Terminal.say("#{pattern} is in the DSL")
        end
      end
    end
  end
end
