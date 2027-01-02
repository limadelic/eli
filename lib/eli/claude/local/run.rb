require_relative '../../config/layers/stack'
require_relative 'scan'
require_relative '../../config/disk'
require_relative '../../output/terminal'
require_relative '../../output/order'
require_relative 'files/targets'
require_relative 'files/texts'

module Eli
  module Claude
    module Local
      class Run
        include Config
        include Output
        Stack = Config::Layers::Stack
        Targets = Files::Targets
        Texts = Files::Texts

        def initialize(argv, dir, home)
          @dir = dir
          @home = home
          @targets = Targets.new(argv, dir)
          @wide = []
        end

        def code
          @stack = Stack.new(@dir, @home)
          config = @stack.check
          return absent if @targets.bare? && @targets.missing.any?

          @texts = Texts.for(@stack)
          [config, clean(config, report(offenses)), absent].max
        end

        def report(found)
          found.each { |path, offense| Terminal.say(offense.cite(path)) }
          notes
          status(found)
        end

        private

        def notes
          @targets.unread.each do |path|
            Terminal.warn(Disk.unread(path, path))
          end
          @wide.each { |path| Terminal.warn("#{path} #{Disk.wide}") }
        end

        def absent
          @targets.missing.each { |name| Terminal.warn(gone(name)) }
          @targets.missing.any? ? 2 : 0
        end

        def gone(name)
          Disk.absent(@targets.shown(name), name)
        end

        def clean(config, code)
          if @targets.bare? && config.zero? && code.zero?
            Terminal.say("#{@targets.names.first} is clean")
          end
          code
        end

        def status(found)
          return 2 if @targets.unread.any? || @wide.any?

          found.any? ? 1 : 0
        end

        def offenses
          sorted(@targets.good.flat_map { |path| pairs(path) })
        end

        def pairs(path)
          scan(path).map { |offense| [path, offense] }
        end

        def sorted(pairs)
          memo = Order.memo
          pairs.each_with_index.sort_by do |(path, offense), at|
            [memo[path], offense.line, memo[offense.id], at]
          end.map(&:first)
        end

        def scan(path)
          Scan.new(Disk.read(path), @texts, path:, mode: @targets.mode).offenses
        rescue Utf16
          @wide << path
          []
        end
      end
    end
  end
end
