require_relative 'lists'
require_relative '../../output/terminal'
require_relative '../../output/error'

module Eli
  module Claude
    module Local
      class Rulebook
        include Output

        def initialize(argv)
          @name = argv.first
        end

        def code
          raise Error, missing unless @name
          raise Error, unknown unless Lists.known?(@name)

          Lists.rules(@name).each { |line| Terminal.say(line) }
          0
        end

        private

        def missing
          'give a rules list, core, fork or local'
        end

        def unknown
          "unknown rules list #{@name}, use core, fork or local"
        end
      end
    end
  end
end
