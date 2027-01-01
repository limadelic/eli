require_relative '../config/disk'
require_relative '../output/terminal'
require_relative 'features'
require_relative 'reader'
require_relative 'legible'
require_relative 'runs'
require_relative 'dsl/steps'

module Eli
  module Cukes
    class Run
      include Config
      include Output

      NoBash = Runs::NoBash
      Steps = Dsl::Steps

      def initialize(argv, dir)
        @argv = argv
        @dir = dir
        @wide = []
      end

      def code
        checked
      rescue NoBash => error
        Terminal.warn(error.message)
        1
      end

      private

      def checked
        return extra if @argv.size > 1
        return missing unless Disk.exist?(full(path))

        report(Features.new(@dir).files(path).sort)
      end

      def path
        @argv.first || 'features'
      end

      def report(list)
        out = found(list) + new_steps
        out.each { |line| Terminal.say(line) }

        return 2 if @wide.any? || list.any? { |file| unreadable?(file) }

        out.empty? ? 0 : 1
      end

      def new_steps
        dsl = Steps.new(@dir, path)
        @wide.concat(dsl.wide)
        dsl.wide.each { |file| notice("#{file} #{Disk.wide}") }
        dsl.findings.map(&:to_s)
      end

      def found(list)
        Terminal.nothing(path) if list.empty?
        list.flat_map { |file| findings(file) }
      end

      def full(file)
        Disk.expand(file, @dir)
      end

      def unreadable?(file)
        Disk.directory?(full(file)) || !Disk.readable?(full(file))
      end

      def missing
        Terminal.warn(gone)
        2
      end

      def gone
        return Disk.absent(path, full(path), nofeatures) if @argv.empty?

        Disk.absent(path, full(path))
      end

      def nofeatures
        'no file features, give the folder of your .feature files'
      end

      def extra
        Terminal.warn('usage: eli cukes [PATH]')
        1
      end

      def findings(file)
        return notice(Disk.unread(file, full(file))) if unreadable?(file)

        checks(scenarios(file)).sort_by(&:line).map { |hit| hit.at(file).to_s }
      rescue Utf16
        @wide << file
        notice("#{file} #{Disk.wide}")
      end

      def checks(scenes)
        Legible.new(scenes).findings + Runs.new(scenes).findings
      end

      def notice(line)
        Terminal.warn(line)
        []
      end

      def scenarios(file)
        scenes = Reader.new(Disk.read(full(file)).lines).scenarios
        Terminal.nothing(file) if scenes.empty?
        scenes
      end
    end
  end
end
