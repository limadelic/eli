require_relative '../config/disk'
require_relative '../output/terminal'
require_relative 'features'
require_relative 'reader'
require_relative 'legible'

module Eli
  module Cukes
    class Run
      include Config
      include Output

      def initialize(argv, dir)
        @argv = argv
        @dir = dir
      end

      def code
        return extra if @argv.size > 1
        return missing unless Disk.exist?(full(path))

        report(Features.new(@dir).files(path).sort)
      end

      private

      def path
        @argv.first || 'features'
      end

      def report(list)
        out = found(list)
        out.each { |line| Terminal.say(line) }

        return 2 if list.any? { |file| unreadable?(file) }

        out.empty? ? 0 : 1
      end

      def found(list)
        Terminal.nothing(path) if list.empty?
        list.flat_map { |file| findings(file) }
      end

      def full(file)
        Disk.expand(file, @dir)
      end

      def unreadable?(file)
        !Disk.readable?(full(file))
      end

      def missing
        Terminal.warn("no file #{path}")
        2
      end

      def extra
        Terminal.warn('usage: eli cukes [PATH]')
        1
      end

      def findings(file)
        return ["#{file} cannot be read"] if unreadable?(file)

        Legible.new(scenarios(file)).findings
          .map { |found| found.at(file).to_s }
      rescue Utf16
        ["#{file} is not UTF-8"]
      end

      def scenarios(file)
        scenes = Reader.new(Disk.read(full(file)).lines).scenarios
        Terminal.nothing(file) if scenes.empty?
        scenes
      end
    end
  end
end
